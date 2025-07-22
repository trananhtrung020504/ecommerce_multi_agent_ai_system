/**
 * Admin Upload Routes
 * Requires: adminAuth middleware
 * Base: /api/admin/upload
 */

import express from 'express'
import { upload } from '../../config/cloudinary/cloudinary.js'
import cloudinary from '../../config/cloudinary/cloudinary.js'

const router = express.Router()

/**
 * POST /api/admin/upload/image
 * Upload single image to Cloudinary
 * Files: image (multipart/form-data)
 * Returns: { url, publicId }
 */
router.post('/image', upload.single('image'), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng chọn ảnh để tải lên',
        code: 'NO_FILE_SELECTED',
      })
    }


    const result = await new Promise((resolve, reject) => {
      const uploadStream = cloudinary.uploader.upload_stream(
        {
          folder: 'admin_ecommerce',
          resource_type: 'auto',
          allowed_formats: ['jpg', 'jpeg', 'png', 'gif', 'webp'],
        },
        (error, result) => {
          if (error) reject(error)
          resolve(result)
        }
      )
      uploadStream.end(req.file.buffer)
    })

    return res.status(200).json({
      success: true,
      message: 'Tải ảnh lên thành công',
      data: {
        url: result.secure_url,
        publicId: result.public_id,
        width: result.width,
        height: result.height,
        format: result.format,
      },
    })
  } catch (error) {
    console.error('Upload error:', error)
    return res.status(500).json({
      success: false,
      message: 'Lỗi khi tải lên ảnh',
      code: 'UPLOAD_ERROR',
    })
  }
})

/**
 * POST /api/admin/upload/multiple
 * Upload multiple images to Cloudinary
 * Files: images (multipart/form-data) - array
 * Returns: [{ url, publicId }, ...]
 */
router.post('/multiple', upload.array('images', 10), async (req, res) => {
  try {
    if (!req.files || req.files.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng chọn ít nhất 1 ảnh',
        code: 'NO_FILES_SELECTED',
      })
    }


    const uploadPromises = req.files.map(
      (file) =>
        new Promise((resolve, reject) => {
          const uploadStream = cloudinary.uploader.upload_stream(
            {
              folder: 'admin_ecommerce',
              resource_type: 'auto',
              allowed_formats: ['jpg', 'jpeg', 'png', 'gif', 'webp'],
            },
            (error, result) => {
              if (error) reject(error)
              resolve(result)
            }
          )
          uploadStream.end(file.buffer)
        })
    )

    const results = await Promise.all(uploadPromises)

    const uploadedFiles = results.map((result) => ({
      url: result.secure_url,
      publicId: result.public_id,
      width: result.width,
      height: result.height,
      format: result.format,
    }))

    return res.status(200).json({
      success: true,
      message: 'Tải ảnh lên thành công',
      data: uploadedFiles,
    })
  } catch (error) {
    console.error('Upload error:', error)
    return res.status(500).json({
      success: false,
      message: 'Lỗi khi tải lên ảnh',
      code: 'UPLOAD_ERROR',
    })
  }
})

/**
 * DELETE /api/admin/upload/:publicId
 * Delete image from Cloudinary
 * Params: publicId
 */
router.delete('/:publicId', async (req, res) => {
  try {
    const { publicId } = req.params

    if (!publicId) {
      return res.status(400).json({
        success: false,
        message: 'Public ID không được cung cấp',
        code: 'MISSING_PUBLIC_ID',
      })
    }


    const result = await cloudinary.uploader.destroy(publicId)

    if (result.result === 'ok') {
      return res.status(200).json({
        success: true,
        message: 'Xóa ảnh thành công',
      })
    } else {
      return res.status(400).json({
        success: false,
        message: 'Không thể xóa ảnh',
        code: 'DELETE_FAILED',
      })
    }
  } catch (error) {
    console.error('Delete error:', error)
    return res.status(500).json({
      success: false,
      message: 'Lỗi khi xóa ảnh',
      code: 'DELETE_ERROR',
    })
  }
})

export default router
