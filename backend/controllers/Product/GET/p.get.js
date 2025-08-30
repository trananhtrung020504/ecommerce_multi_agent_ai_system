import { response } from "express";
import Category from "../../../models/category/category.js";
import Product from "../../../models/product/product.js";
import Profile from '../../../models/user/profile.model.js'
import mongoose from "mongoose";


export const getProductsHomePage = async (req,res) => {
    const products = await Product.find().lean().select('name slug isHot price media viewCount averageScore stock')

    return res.status(200).json({
        message: "Lấy sản phẩm thành công",
        products
    })
}

export const getProductByCategory = async (req,res) => {
    const {categoryId} = req.params
    const {pages,limit} = req.query

    const currentPage = pages || 1
    const limitProduct = limit || 8
    const skip = (currentPage - 1) * limitProduct
    const products = await Product.find({categories: categoryId}).lean().select('name slug isHot price media viewCount averageScore stock').skip(skip).limit(limit)







    return res.status(200).json({
        length: products.length,
        message: "Lấy sản phẩm theo thể loại thành công",
        products
    })
}

export const getDetailProductById = async (req,res) => {
    const {productId} = req.params

    if(!productId){
        return res.status(400).json({
            message: "Không nhận được mã sản phẩm"
        })
    }

    console.log(productId);

    const product = await Product.findByIdAndUpdate(productId,{$inc:{viewCount:1}},{new:true}).lean().populate([
        {path:"categories",select:"_id name slug image"}
    ])

    const profile = await Profile.findOne({userId:product.userId}).select('fullName avatar')

    return res.status(200).json({
        message: "Lấy thông tin chi tiết sản phẩm thành công",
        product: {
            ...product,
            profile
        }
    })

}

export const getProductsByCondition = async (req,res) => {
    const queries = {...req.query}

    const array = ['pages','limit','fields','sort']

    array.forEach((item) => delete queries[item])



    if(queries.name){
        queries.name = {$regex : queries.name, $options: 'i'}
    }

    let query = Product.find(queries)

    if(req.query.sort){
        const sortBy = req.query.sort.split(',').join(' ')
        query = query.sort(sortBy)
    }else{
        query = query.sort('-createdAt')
    }

    if(req.query.fields){
        const fields = req.query.fields.split(',').join(' ')
        query = query.select(fields)
    }else {
        query = query.select('name slug isHot price media viewCount averageScore stock')
    }

    const limit = req.query.limit || 8

    const totalDocuments = await Product.countDocuments(query)
    const totalPages = Math.ceil(totalDocuments / limit)

    const pages = req.query.pages
    const skip = (pages-1) * limit
    query = query.skip(skip).limit(limit)

    const products = await query

    if(!products || products.length === 0){
        return res.status(200).json({
            products: [],
            totalPages: 1
        })
    }

    return res.status(200).json({
        totalPages,
        totalDocuments,
        products,
    })
}