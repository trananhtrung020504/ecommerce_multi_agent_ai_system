import Banner from '../../../../models/banner/banner.js'
import { uploadImageOrVideo } from '../../../../services/upload.service.js'

const transformBanner = (banner) => ({
    ...banner.toObject(),
    type: banner.type,
    media: {
        url: banner.media?.url || '',
        publicId: banner.media?.publicId || ''
    }
})

export const createBanner = async (req, res) => {
    try {
        if (!req.files || req.files.length === 0) {
            return res.status(400).json({
                success: false,
                message: `Không nhận được file để upload`
            })
        }

        const mediaFiles = req.files
        const mediaType = req.body?.type || 'image'
        const allValid = mediaType === 'image' || mediaType === 'video'

        if (!allValid) {
            return res.status(400).json({
                success: false,
                message: `Chỉ nhận File Ảnh | Video`
            })
        }

        const uploadPromise = mediaFiles.map(async (file) => {
            const buffer = file.buffer
            const type = file.mimetype.split('/')[0]
            return uploadImageOrVideo(buffer, type, 'banner', 'Admin upload banner')
        })

        const results = await Promise.all(uploadPromise)


        const banner = await Banner.create({
            type: mediaType,
            media: {
                url: results[0].url,
                publicId: results[0].publicId
            }
        })

        const transformedData = transformBanner(banner)

        return res.status(201).json({
            success: true,
            message: `Đã tạo thành công banner`,
            data: transformedData
        })
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        })
    }
}
