#!/usr/bin/env python3
"""生成应用下载二维码 PNG。

用法：
    python tools/gen_qrcode.py [下载地址] [输出路径]

不传参数时，使用与 lib/config/settings.dart 中 kDefaultDownloadUrl 一致的占位地址。
出包并托管 APK 后，把真实下载地址作为第一个参数传入，即可重新生成二维码。
"""

import sys

import qrcode

DEFAULT_URL = "https://example.com/schedule-book/app-release.apk"
DEFAULT_OUT = "assets/qrcode_download.png"


def main() -> None:
    url = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_URL
    out = sys.argv[2] if len(sys.argv) > 2 else DEFAULT_OUT

    qr = qrcode.QRCode(
        version=None,
        error_correction=qrcode.constants.ERROR_CORRECT_M,
        box_size=12,
        border=2,
    )
    qr.add_data(url)
    qr.make(fit=True)

    img = qr.make_image(fill_color="black", back_color="white")
    img.save(out)
    print(f"QR saved: {out}  ->  {url}")


if __name__ == "__main__":
    main()
