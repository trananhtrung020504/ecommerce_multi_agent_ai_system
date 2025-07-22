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

export const updateBanner = async (req, res) => {
    try {
        const { id } = req.params
        const mediaType = req.body?.type || 'image'


        if (req.files && req.files.length > 0) {
            const allValid = mediaType === 'image' || mediaType === 'video'

            if (!allValid) {
                return res.status(400).json({
                    success: false,
                    message: `Chỉ nhận File Ảnh | Video`
                })
            }

            const uploadPromise = req.files.map(async (file) => {
                const buffer = file.buffer
                const type = file.mimetype.split('/')[0]
                return uploadImageOrVideo(buffer, type, 'banner', 'Admin update banner')
            })

            const results = await Promise.all(uploadPromise)

            const banner = await Banner.findByIdAndUpdate(
                id,
                {
                    type: mediaType,
                    media: {
                        url: results[0].url,
                        publicId: results[0].publicId
                    }
                },
                { new: true, runValidators: true }
            )

            if (!banner) {
                return res.status(404).json({ success: false, message: "Không tìm thấy banner" })
            }

            const transformedData = transformBanner(banner)

            return res.status(200).json({
                success: true,
                data: transformedData
            })
        } else {
            return res.status(400).json({
                success: false,
                message: 'Không nhận được file để upload'
            })
        }
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi update banner: ${error.message}`
        })
    }
}
