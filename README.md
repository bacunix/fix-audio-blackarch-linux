# how to use


sudo cp fix-audio.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/fix-audio.sh
sudo cp fix-audio-once.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable fix-audio-once.service
