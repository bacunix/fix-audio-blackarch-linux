sudo tee /etc/modprobe.d/alsa-power-save.conf <<< "options snd_hda_intel power_save=0 power_save_controller=N"

sudo tee /etc/modprobe.d/alsa-model.conf <<< "options snd_hda_intel model=dell-headset-multi"

sudo reboot
