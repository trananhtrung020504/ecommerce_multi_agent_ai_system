import Banner from '../../../../models/banner/banner.js'

export const getBanners = async (req, res) => {
    try {
        const banners = await Banner.find().select('-__v').lean();


        const transformedBanners = banners.map(b => ({
            ...b,
            image: b.media?.url || '',
            isActive: true,
            title: `Banner ${b._id.toString().slice(-4)}`,
            position: 0
        }));

        return res.status(200).json({
            success: true,
            data: transformedBanners
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
}
