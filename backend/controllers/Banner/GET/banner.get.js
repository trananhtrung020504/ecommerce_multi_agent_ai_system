
import Banner from '../../../models/banner/banner.js'
export const getBanner = async (req,res) => {
    const banners = await Banner.find().select('-__v')












    return res.status(200).json({
        banners
    })
}