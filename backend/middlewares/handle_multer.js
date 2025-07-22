import multer from "multer"

export const handleMulterFileLimit = (maxFiles) => {
    return (err,req,res,next) => {
        if(err instanceof multer.MulterError){
            if(err.code === 'LIMIT_UNEXPECTED_FILE'){
                return res.status(400).json({
                    message : `Chỉ được upload tối đa: ${maxFiles} file`
                })
            }
            return res.status(400).json({
                message: err.message
            })
        }
        next(err)
    }
}