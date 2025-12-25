export const sendVerifyEmailTemplates = `
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8" />
  <title>Email</title>
</head>

<body style="margin:0;padding:0;background:#f5f5f5;">
  <table width="100%" cellpadding="0" cellspacing="0">
    <tr>
      <td align="center">

        <!-- Container -->
        <table width="600" cellpadding="0" cellspacing="0" style="background:#ffffff;font-family:Arial,Helvetica,sans-serif;">

          <!-- Header -->
          <tr>
            <td style="background:#321E8C;padding:12px 20px;">
              <table width="100%">
                <tr>
                  <td width="80">
                    <img
                      src="https://res.cloudinary.com/dtyhhlovk/image/upload/v1766228826/logo12_wflvn9.png"
                      width="71"
                      height="71"
                      style="display:block;border:0;"
                    />
                  </td>
                  <td style="color:#fff;">
                    <div style="font-size:21px;">TRƯỜNG ĐẠI HỌC VĂN HIẾN</div>
                    <div style="font-size:14px;">Thành Nhân trước thành Danh</div>
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Content -->
          <tr>
            <td style="padding:40px 20px;text-align:center;">
              <div style="font-size:20px;color:#555;margin-bottom:24px;">
                Mã xác nhận của bạn là
              </div>

              <div style="font-size:50px;font-weight:bold;font-style:italic;margin-bottom:24px;">
                020504
              </div>

              <div style="font-size:19px;color:#555;font-style:italic;margin-bottom:32px;">
                (Mã này sẽ hết hạn sau 1 tiếng)
              </div>

              <div style="font-size:15px;color:#444;text-align:left;line-height:1.6;">
                <strong style="color:#15c;">Trường Đại Học Văn Hiến</strong>
                sẽ không bao giờ gửi email cho bạn và yêu cầu bạn tiết lộ hoặc xác minh mật khẩu,
                số thẻ tín dụng hoặc số tài khoản ngân hàng của mình.
                <br /><br />
                Nếu nhận được email đáng ngờ, hãy báo cáo về
                <strong style="color:#15c;">info@vhu.edu.vn</strong>
                hoặc
                <strong style="color:#15c;">anhtrung02052004@gmail.com</strong>
              </div>
            </td>
          </tr>

        </table>

      </td>
    </tr>
  </table>
</body>
</html>
`;

export const sendVerificationSucessEmailTemplate=`<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8" />
  <title>Email</title>
</head>

    <body style="margin:0;padding:0;background:#f5f5f5">
        <table width="100%" cellpadding="0" cellspacing="0">
            <tr>
                <td align="center">

                    <!-- Container -->
                    <table width="800" cellpadding="0" cellspacing="0" style="background:#ffffff;font-family:Arial,Helvetica,sans-serif;">

                        <!-- Logo -->
                        <tr>
                            <td style="background:#321E8C;padding:12px 20px;">
                                <table width="100%">
                                    <tr>
                                        <td width="80">
                                            <img
                                            src="https://res.cloudinary.com/dtyhhlovk/image/upload/v1766228826/logo12_wflvn9.png"
                                            width="71"
                                            height="71"
                                            style="display:block;border:0;"
                                            />
                                        </td>
                                        <td style="color:#fff;">
                                            <div style="font-size:21px;">TRƯỜNG ĐẠI HỌC VĂN HIẾN</div>
                                            <div style="font-size:14px;">Thành Nhân trước thành Danh</div>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>

                        <!-- Content -->
                        <tr>
                            <td style="padding:40px 20px;text-align:center;">
                                <div style="font-size:20px;color:#555;margin-bottom:24px;">
                                    TRƯỜNG ĐẠI HỌC VĂN HIẾN THÔNG BÁO
                                </div>

                                <div style="font-size:25px;font-weight:bold;font-style:italic;margin-bottom:24px;">
                                    TÀI KHOẢN CỦA BẠN ĐÃ ĐƯỢC XÁC THỰC THÀNH CÔNG
                                </div>

                                <div style="font-size:17px;color:#555;font-style:italic;margin-bottom:32px;">
                                    (Đây là tin nhắn thông báo)
                                </div>

                                <div style="font-size: 19px; margin-bottom: 32px;">
                                    QUÉT QR ĐỂ NHẬN KHUYỄN MÃI RIÊNG CHO TÀI KHOẢN CỦA BẠN
                                    <p style="color: #555; font-style: italic; font-size: 17px;">(Mỗi QR chỉ sử dụng được 1 lần duy nhất)</p>
                                </div>

                                <img src="./qr.png" style="margin-bottom: 32px; width: 250px; height: 250px; object-fit: cover;"/>


                                <div style="font-size:15px;color:#444;text-align:left;line-height:1.6;">
                                    <strong style="color:#15c;">Trường Đại Học Văn Hiến</strong>
                                    sẽ không bao giờ gửi email cho bạn và yêu cầu bạn tiết lộ hoặc xác minh mật khẩu,
                                    số thẻ tín dụng hoặc số tài khoản ngân hàng của mình.
                                    <br /><br />
                                    Nếu nhận được email đáng ngờ, hãy báo cáo về
                                    <strong style="color:#15c;">info@vhu.edu.vn</strong>
                                    hoặc
                                    <strong style="color:#15c;">anhtrung02052004@gmail.com</strong>
                                </div>
                            </td>
                        </tr>

                    </table>

                </td>
            </tr>
        </table>
    </body>
</html>`
