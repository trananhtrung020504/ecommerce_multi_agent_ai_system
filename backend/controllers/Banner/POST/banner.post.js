import Banner from '../../../models/banner/banner.js'
import { uploadImageOrVideo } from '../../../services/upload.service.js'

export const createBanner = async (req,res) =>{
    if(req.files.length === 0){
        return res.status(400).json({
            message: `Không nhận được file để upload`
        })
    }

    const mediaTypes = req.files.map((file) => file.mimetype.split('/')[0])
    const allValid = mediaTypes.every(type => type === 'image' || type === 'video')


    if(!allValid){
        return res.status(400).json({
            message: `Chỉ nhận File Ảnh | Video`
        })
    }

    const uploadPromise = req.files.map(async (file) => {
        const buffer = file.buffer
        const type = file.mimetype.split('/')[0]
        return uploadImageOrVideo(buffer,type,'banner','Upload ở banner')
    })

    const results = await Promise.all(uploadPromise)



    const createBannerPromises = results.map((result,i) => {
        return Banner.create({
            type : mediaTypes[i],
            media:{
                url : result.url,
                publicId: result.publicId
            }
        })
    })


    const banners = await Promise.all(createBannerPromises)

    return res.status(200).json({
        message: `Đã tạo thành công ${req.files.length} banner`,
        banners
    })
}