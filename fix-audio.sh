#!/bin/bash
# fix-audio.sh - dành cho Arch Linux, sửa card âm thanh Intel bị mất sau khi khởi động
# Chạy bởi systemd oneshot, chỉ chạy một lần

set -u

LOG="/var/log/fix-audio.log"
exec >>"$LOG" 2>&1
echo "===== $(date) bắt đầu sửa âm thanh ====="

# Nếu card âm thanh đã bình thường thì thoát
if aplay -l 2>/dev/null | grep -q "card"; then
    echo "Card âm thanh đã bình thường, không cần sửa."
    exit 0
fi

# 1. Đảm bảo module đã được nạp
modprobe snd_hda_intel
sleep 0.5

# 2. Tắt tiết kiệm điện (then chốt, tránh sau khi sửa lại ngủ mất)
echo "options snd_hda_intel power_save=0 power_save_controller=N" > /etc/modprobe.d/alsa-power-save.conf

# 3. Ép buộc dùng HDA driver (tránh DSP nhận diện sai)
echo "options snd_intel_dspcfg dsp_driver=1" > /etc/modprobe.d/alsa-intel.conf

# 4. Nếu thiết bị đã được bind thì trước tiên unbind
if [ -e /sys/bus/pci/devices/0000:00:1f.3/driver ]; then
    echo "0000:00:1f.3" > /sys/bus/pci/drivers/snd_hda_intel/unbind 2>/dev/null
    sleep 0.3
fi

# 5. Gỡ bỏ thiết bị PCI rồi quét lại
echo 1 > /sys/bus/pci/devices/0000:00:1f.3/remove 2>/dev/null
sleep 1
echo 1 > /sys/bus/pci/rescan 2>/dev/null
sleep 2

# 6. Ép buộc driver và bind
echo "snd_hda_intel" > /sys/bus/pci/devices/0000:00:1f.3/driver_override 2>/dev/null
echo "0000:00:1f.3" > /sys/bus/pci/drivers/snd_hda_intel/bind 2>/dev/null
sleep 1

# 7. Kiểm tra kết quả
if aplay -l 2>/dev/null | grep -q "card"; then
    echo "Sửa thành công:"
    aplay -l
    exit 0
else
    echo "Sửa thất bại, vẫn không tìm thấy card âm thanh. dmesg gần đây:"
    dmesg | tail -20
    exit 1
fi
