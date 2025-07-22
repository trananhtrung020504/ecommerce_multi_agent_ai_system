import Banner from '../../../../models/banner/banner.js'
import { deleteImageOrVideo } from '../../../../services/upload.service.js'

export const deleteBanner = async (req, res) => {
    try {
        const { id } = req.params
        const banner = await Banner.findById(id)

        if (!banner) {
            return res.status(404).json({
                success: false,
                message: "Không tìm thấy banner"
            })
        }

        if (banner.media?.publicId) {
            await deleteImageOrVideo(banner.media.publicId, banner.type || 'image', 'Banner')
        }

        await Banner.findByIdAndDelete(id)

        return res.status(200).json({
            success: true,
            message: "Xoá banner thành công"
        })
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        })
    }
}

export const deleteAllBanners = async (req, res) => {
    try {
        const banners = await Banner.find({}).lean()

        if (!banners || banners.length === 0) {
            return res.status(404).json({
                success: false,
                message: "Không tìm thấy banner nào"
            })
        }

        const deletePromises = banners
            .filter(b => b.media?.publicId)
            .map(b => deleteImageOrVideo(b.media.publicId, b.type || 'image', 'Banner'))

        await Promise.all(deletePromises)
        await Banner.deleteMany({})

        return res.status(200).json({
            success: true,
            message: "Xoá thành công tất cả banner"
        })
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        })
    }
}
