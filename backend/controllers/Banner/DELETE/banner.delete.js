import Banner from "../../../models/banner/banner.js"
import { deleteImageOrVideo } from "../../../services/upload.service.js"

export const deleteAllBanner = async (req,res) => {
    const banners = await Banner.find({}).lean()


    if(!banners || banners.length === 0){
        return res.status(404).json({
            message: "Không tìm thấy banner nào"
        })
    }


    const deletePromises = banners.filter(b => b.media?.publicId).map(b => deleteImageOrVideo(b.media.publicId,'image','Banner'))

    await Promise.all(deletePromises)

    await Banner.deleteMany({})

    return res.status(200).json({
        message: "Xoá thành công tất cả banner",
        banners
    })
}