


import mongoose from "mongoose";

const productCounterSchema = mongoose.Schema({
    _id: {
        type: String,
        default: 'product',
    },
    seq: {
        type: Number
    }

    /*
        Lấy product code
        async function getNextProductNumber() {
            const counter = await Counter.findOneAndUpdate(
                { _id: "product" },
                { $inc: { seq: 1 } },
                { new: true, upsert: true }
            );

            return counter.seq;
        }

        Tạo product code
        const seq = await getNextProductNumber();
        const productCode = `SP_${String(seq).padStart(5, '0')}`;


    */
},{
    timestamps: true
})

const ProductCounter = mongoose.model('ProductCounter',productCounterSchema)

export default ProductCounter