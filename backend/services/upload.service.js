import cloudinary from '../config/cloudinary/cloudinary.js'
export const uploadImageOrVideo = (buffer,type,folderName,where) => {
    return new Promise((resolve,reject) => {
        cloudinary.uploader.upload_stream(
            {
                folder: `FoodVHU/${folderName}`,
                resource_type: type
            },
            (error,result) => {
                if(error) reject(error)
                console.log(`Đã upload (Ảnh | Video) ${where} `);
                console.log('result: ',result);
                resolve({
                    url : result.secure_url,
                    publicId: result.public_id
                })
            }
        ).end(buffer)
    })
}

export const deleteImageOrVideo = (publicId,type,folderName) => {
    return new Promise((resolve,reject) => {
        cloudinary.uploader.destroy(
            publicId,
            {
                resource_type: type
            },
            (err,res) => {
                if(err) return reject(err)

                console.log(`Đã xoá file Cloudinary: ${publicId}`);
                resolve(res)
            }
        )
    })
}

export const uploadQrToCloudinary = (buffer) => {
    return new Promise((resolve,reject) => {
        cloudinary.uploader.upload_stream(
            {
                folder: 'FoodVHU/qr',
                resource_type: 'image',
            },
            (error,result) => {
                if(error) reject(error)
                console.log('Result:',result);
                resolve({
                    secure_url: result.secure_url,
                    publicId: result.public_id.split('/').pop()
                })
            }
        ).end(buffer)

    })
}