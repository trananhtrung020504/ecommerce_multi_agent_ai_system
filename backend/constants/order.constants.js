/**
 * Order status constants
 * Giữ consistent các trạng thái đơn hàng trên cả backend và frontend
 */
export const ORDER_STATUS = {
    PENDING: 'Pending',
    CONFIRMED: 'Confirmed',
    PREPARING: 'Preparing',
    READY: 'Ready',
    DELIVERING: 'Delivering',
    COMPLETED: 'Completed',
    CANCELLED: 'Cancelled'
}

/**
 * Vietnamese order status labels (for UI display)
 */
export const ORDER_STATUS_VI = {
    'Pending': 'Chờ xác nhận',
    'Confirmed': 'Đã xác nhận',
    'Preparing': 'Đang chuẩn bị',
    'Ready': 'Sẵn sàng',
    'Delivering': 'Đang giao',
    'Completed': 'Hoàn thành',
    'Cancelled': 'Đã hủy'
}

/**
 * Review status constants
 */
export const REVIEW_STATUS = {
    PENDING: 'Chưa đánh giá',
    REVIEWED: 'Đã đánh giá'
}

/**
 * Order status transitions - define which statuses can transition to which
 */
export const ALLOWED_STATUS_TRANSITIONS = {
    'Pending': ['Confirmed', 'Cancelled'],
    'Confirmed': ['Preparing', 'Cancelled'],
    'Preparing': ['Ready', 'Cancelled'],
    'Ready': ['Delivering', 'Cancelled'],
    'Delivering': ['Completed'],
    'Completed': [],
    'Cancelled': []
}
