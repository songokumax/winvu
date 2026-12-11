#!/bin/bash
set -e

echo "Vui lòng chọn phiên bản Windows Server để tải:"
echo "1. Windows Server 2012 R2"
echo "2. Windows Server 2016"
echo "3. Windows Server 2019"
echo "4. Windows 10 Lite"
echo "5. Windows 10 Pro"
read -p "Nhập lựa chọn (1-5): " choice

if [[ ! "$choice" =~ ^[1-5]$ ]]; then
    echo "Lựa chọn không hợp lệ!"
    exit 1
fi

LINK_LIST_URL="https://raw.githubusercontent.com/songokumax/winvu/refs/heads/main/linkwin.txt"
echo "Tải danh sách win..."
curl -sSL "$LINK_LIST_URL" -o /tmp/linklist.txt

DOWNLOAD_URL=""
while IFS="|" read -r url ver; do
    if [[ "$ver" == "$choice" ]]; then
        echo -n "Kiểm tra link: $url ... "
        if curl --head --silent --fail "$url" > /dev/null; then
            echo "OK"
            DOWNLOAD_URL="$url"
            break
        else
            echo "die"
        fi
    fi
done < /tmp/linklist.txt

if [[ -z "$DOWNLOAD_URL" ]]; then
    echo "Không tìm được link hoạt động!"
    exit 1
fi

# Đảm bảo không phân vùng nào trên vda đang bị mount
umount /dev/vda* 2>/dev/null || true

echo "Đang tải, giải nén và ghi trực tiếp lên /dev/vda..."
wget -O - "$DOWNLOAD_URL" | gunzip -c | dd of=/dev/vda bs=4M status=progress

sync
rm -f /tmp/linklist.txt
echo "Hoàn tất! Bạn có thể tắt VPS, tháo ISO và khởi động lại."
