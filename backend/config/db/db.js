import mongoose from "mongoose";
import { ENV_VAR } from "../env_var/ENV_VAR.js";
import Product from "../../models/product/product.js";
import ProductCounter from "../../models/product/product_counter.js";
import Profile from "../../models/user/profile.model.js";
import ProductReviewPermission from "../../models/product/product_review_permission.js";


export const connectDB = async (req,res) => {
    try{
        const conn = await mongoose.connect(ENV_VAR.MONGO_URI)
        await Promise.all([
            Product.syncIndexes(),
            ProductCounter.syncIndexes(),
            Profile.syncIndexes(),
            ProductReviewPermission.syncIndexes()
        ])
        console.log(`Đã kết nối tới cơ sở dữ liệu: ${conn.connection.host}`);
    }catch(e){
        console.log(`Lỗi khi kết nối tới cơ sở dữ liệu ${e.message}`);
        process.exit(1)
    }
}