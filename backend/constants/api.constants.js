/**
 * API response messages - centralized for consistency
 */
export const API_MESSAGES = {

    SUCCESS: 'Thành công',
    CREATED: 'Tạo mới thành công',
    UPDATED: 'Cập nhật thành công',
    DELETED: 'Xóa thành công',


    NO_TOKEN: 'Không tìm thấy token',
    INVALID_TOKEN: 'Token không hợp lệ',
    TOKEN_EXPIRED: 'Token đã hết hạn',
    UNAUTHORIZED: 'Không được phép',


    ORDER_NOT_FOUND: 'Không tìm thấy đơn hàng',
    INVALID_ORDER_STATUS: 'Trạng thái đơn hàng không hợp lệ',
    INVALID_STATUS_TRANSITION: 'Không thể chuyển từ trạng thái này',


    REVIEW_NOT_FOUND: 'Không tìm thấy đánh giá',
    REVIEW_ALREADY_EXISTS: 'Đã tồn tại đánh giá cho sản phẩm này',
    INVALID_RATING: 'Rating phải từ 1 đến 5',


    VALIDATION_ERROR: 'Dữ liệu không hợp lệ',
    REQUIRED_FIELD_MISSING: 'Thiếu trường bắt buộc',


    SERVER_ERROR: 'Lỗi máy chủ',
    DATABASE_ERROR: 'Lỗi cơ sở dữ liệu'
}

/**
 * HTTP Status codes mapping
 */
export const HTTP_STATUS = {
    OK: 200,
    CREATED: 201,
    BAD_REQUEST: 400,
    UNAUTHORIZED: 401,
    FORBIDDEN: 403,
    NOT_FOUND: 404,
    CONFLICT: 409,
    SERVER_ERROR: 500
}
