from contextlib import asynccontextmanager
import aiosqlite
import json
from datetime import datetime
from fastapi import FastAPI, Request, Depends, HTTPException
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from config.db.mongodb import get_database
from langchain_openai import ChatOpenAI
from langchain_core.messages import HumanMessage, SystemMessage
from langgraph.checkpoint.sqlite.aio import AsyncSqliteSaver
from langgraph.types import Command
from utils.format.format_doc import format_mongo_doc


llm = ChatOpenAI(model="gpt-4o-mini", temperature=0)
db = get_database()


from utils.extract.extract_sku import _product_extract_sku , order_extract_sku
from graph.graph import graph as chat_graph_builder


@asynccontextmanager
async def lifespan(app: FastAPI):
    async with aiosqlite.connect("checkpoints.db") as conn:
        checkpointer = AsyncSqliteSaver(conn)
        app.state.chat_graph = chat_graph_builder.compile(
            checkpointer=checkpointer,
        )
        print("LangGraph ready!")
        yield
        print("LangGraph shutdown")


app = FastAPI(lifespan=lifespan)


app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5000",     
        "http://127.0.0.1:5000",     
        "http://10.0.2.2:5000",       
    ],
    allow_credentials=True,
    allow_methods=["*"],  
    allow_headers=["*"],  
)



@app.exception_handler(HTTPException)
async def http_exception_handler(request: Request, exc: HTTPException):
    """
    Custom HTTPException handler to ensure consistent error response format.

    If detail is already a dict with 'success' key → return as-is
    Otherwise → wrap in standard format matching Node.js

    Node.js format:
    {
        "success": false,
        "message": "TokenExpiredError"
    }
    """
    if isinstance(exc.detail, dict) and "message" in exc.detail:
        return JSONResponse(
            status_code=exc.status_code,
            content=exc.detail,
            headers=exc.headers,
        )
    else:
        return JSONResponse(
            status_code=exc.status_code,
            content={"success": False, "message": str(exc.detail)},
            headers=exc.headers,
        )



class IntentModel(BaseModel):
    question: str


class ChatModel(BaseModel):
    question: str
    thread_id: str  # Required - no default
    user_id: str = ""  # Thêm user_id để track chat history


@app.get('/intent')
async def intentPredict(data: IntentModel):
    result = llm.invoke([
        SystemMessage(content="""
        Bạn là một trợ lí phân loại ý định (Intent Classifier)
        Phân tích câu hỏi và trả về đúng 1 trong các loại intent:
        1. app_question  2. product_detail  3. product_detail_missing_field
        4. products  5. unknown
        CHỈ TRẢ về đúng 1 chuỗi intent, KHÔNG giải thích.
        """),
        HumanMessage(content=data.question)
    ])
    return {"intent": result.content}




async def _invoke_new(chat_graph, question: str, userId: str, authToken: str, config: dict):
    """Chạy graph mới hoàn toàn từ đầu với câu hỏi hiện tại."""
    return await chat_graph.ainvoke(
        {
            "messages": [HumanMessage(content=question)],
            "intent": "",
            "tool_call_count": 0,
            "userId": userId,
            "authToken": authToken
        },
        config=config
    )


@app.post('/chat')
async def chat(data: ChatModel, request: Request):
    """
    Chat endpoint - receives user question and processes via LangGraph.

    Auth: Node.js verifies JWT before calling this endpoint.
    user_id is passed in request body (trusted from Node.js).
    """
    #  Validate required fields 
    if not data.question or not data.question.strip():
        return {
            "success": False,
            "message": "question is required and cannot be empty"
        }

    if not data.thread_id or not data.thread_id.strip():
        return {
            "success": False,
            "message": "thread_id is required and cannot be empty"
        }

    user_id = (data.user_id or "").strip()
    auth_header = request.headers.get("Authorization", "")

    print(f"Received chat request: question='{data.question}', thread_id='{data.thread_id}', user_id='{user_id}'")

    if not user_id:
        return {
            "success": False,
            "message": "user_id is required and cannot be empty"
        }

    #  Bước 1: Lấy graph đã compile từ app state
    # Khi app khởi động, graph được compile 1 lần và lưu vào app.state
    # Mỗi request lấy ra dùng, không compile lại
    chat_graph = request.app.state.chat_graph

    # Bước 2: Xác định thread đang làm việc 
    # thread_id là định danh của 1 cuộc hội thoại
    # LangGraph dùng thread_id để tìm đúng state trong SQLite
    config = {"configurable": {"thread_id": data.thread_id}}

    # Bước 3: Kiểm tra thread có đang bị interrupt không 
    # aget_state truy vấn SQLite, lấy state hiện tại của thread này
    # current_state.next có giá trị → graph đang dừng giữa chừng tại 1 node, chờ input
    # current_state.next rỗng      → graph chưa chạy hoặc đã chạy xong về END
    current_state = await chat_graph.aget_state(config)
    # is_interrupted = bool(current_state and current_state.next)
    interrupted_node = current_state.next if current_state else []
    is_interrupted = len(interrupted_node) > 0

    #  Bước 4: Xử lý request dựa trên trạng thái interrupt 
    try:
        if is_interrupted:
            # Thread đang dừng tại missing_sku_node, chờ SKU
            # Kiểm tra câu hỏi mới có chứa SKU không

            sku = None
            if(interrupted_node[0] == "product_missing_sku_node"):
                sku = _product_extract_sku(data.question)
            elif(interrupted_node[0] == "order_missing_sku_node"):
                sku = order_extract_sku(data.question)

            if sku:
                # User cung cấp SKU → resume graph từ chỗ đã dừng
                # graph tiếp tục chạy từ dòng sau interrupt() trong missing_sku_node
                result = await chat_graph.ainvoke(
                    Command(resume=data.question),
                    config=config
                )
            else:
                # User hỏi chủ đề khác → LangGraph tự động clear .next
                # khi nhận input mới (không phải Command resume), chạy lại từ đầu
                result = await _invoke_new(chat_graph, data.question, user_id, auth_header, config)
        else:
            # Thread chưa interrupt → chạy graph bình thường từ đầu
            result = await _invoke_new(chat_graph, data.question, user_id, auth_header, config)

    except Exception as e:
        print(f" ainvoke error: {e}")
        result = None

    # Bước 5: Kiểm tra graph có vừa tạo interrupt mới không
    # Sau khi ainvoke xong, hỏi lại state
    # vì graph có thể vừa dừng tại interrupt() trong missing_sku_node
    new_state = await chat_graph.aget_state(config)
    new_interrupted = new_state if new_state.next else []
    just_interrupted = len(new_interrupted) > 0

    # Bước 6: Xử lý trường hợp graph vừa bị interrupt 
    # Lấy câu hỏi mà AI muốn gửi trong interrupt để trả về client thôi
    if just_interrupted:
        # Lấy giá trị interrupt() đã truyền vào trong node
        # interrupt(ask_response.model_dump_json()) → value là JSON string
        interrupt_value = None
        for task in new_state.tasks:
            if hasattr(task, 'interrupts') and task.interrupts:
                interrupt_value = task.interrupts[0].value
                break

        # Parse interrupt_value thành dict để trả về Flutter
        if interrupt_value:
            try:
                # Trước đó đã .dump_ Parse String Json thành Json
                answer = json.loads(interrupt_value)
            except Exception:
                answer = {"type": "error", "message": interrupt_value}
        else:
            answer = {"type": "error", "message": f"interrupt_value is None, tasks={new_state.tasks}"}

        # Trả về response báo cho Flutter biết đang chờ thêm thông tin
        # Flutter dùng flag is_interrupted=True để biết đang trong luồng interrupt
        return {
            "answer": answer, # Bao gồm type và message đã truyền vào lúc interrupt
            "thread_id": data.thread_id,
            "debug": {
                "intent": new_state.values.get('intent'),
                "is_interrupted": True,
            }
        }

    # Bước 7: Xử lý trường hợp có lỗi 
    # result = None khi ainvoke throw exception ở Bước 4
    if result is None:
        return {
            "answer": {"type": "error", "message": "Có lỗi xảy ra, thử lại nhé!"},
            "thread_id": data.thread_id,
            "debug": {"is_interrupted": False}
        }

    # ── Bước 8: Graph chạy xong bình thường → lấy response cuối cùng ────────
    # messages[-1] luôn là AIMessage chứa JSON response
    # Vì mọi node đều kết thúc bằng append AIMessage(JSON) vào messages
    raw = result['messages'][-1].content
    try:
        answer = json.loads(raw)
    except Exception:
        answer = {"type": "error", "message": raw}

    return {
        "answer": answer,
        "thread_id": data.thread_id,
        "debug": {
            "intent": result.get('intent'),
            "is_interrupted": False,
        }
    }


@app.get('/products')
async def getProducts():
    product_col = db['products']
    pd_result = await product_col.find().sort([('createdAt', -1)]).limit(3).to_list(length=3)
    products = [format_mongo_doc(p) for p in pd_result]
    return {"products": products}














@app.get('/products')
async def getProducts():
    product_col = db['products']
    pd_result = await product_col.find().sort([('createdAt', -1)]).limit(3).to_list(length=3)
    products = format_mongo_doc(pd_result)
    return {"products": products}

