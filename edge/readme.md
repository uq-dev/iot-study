## irrp.py
### 参考
irrpによる実装
https://abyz.me.uk/rpi/pigpio/index.html
https://abyz.me.uk/rpi/pigpio/examples.html#Python%20code



### 赤外線記録例

```
python3 irrp.py -r -g18 -f codes.json rayair:on --no-confirm --post 130
```

### 実行例

```
python3 irrp.py -p -g22 -f codes.json light:on
python3 irrp.py -p -g22 -f codes.json light:off
```

## 自動起動

Raspberry Pi 起動時に自動実行させ、落ちた場合も自動復旧させるには **`systemd` のサービス**として登録するのが確実（Wi-Fi 接続待ちや `pigpiod` の起動順も制御可能）。

### 1. サービス定義ファイルの作成

Raspberry Pi 上で以下を実行して `/etc/systemd/system/led-iot.service` を作成。

```bash
sudo tee /etc/systemd/system/led-iot.service > /dev/null <<'EOF'
[Unit]
Description=LED IoT Edge Shadow Client
After=network-online.target pigpiod.service
Wants=network-online.target pigpiod.service

[Service]
Type=simple
User=#user#
Group=#user#
WorkingDirectory=/home/#user#/git/iot-study/edge
Environment=PYTHONUNBUFFERED=1
ExecStart=/bin/bash /home/#user#/git/iot-study/edge/start.sh
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF
```

**ポイント:**
- `WorkingDirectory=/#git_dir#/iot-study/edge`: start.sh 内の相対パス（`./venv` や `iot_client.py`、`led-device-01.cert.pem` 等）をそのまま動かすために必須。
- `After=network-online.target pigpiod.service` + `Restart=always` / `RestartSec=10`: 起動直後に Wi-Fi がまだ繋がっていなくても 10 秒後に自動再試行。
- `Environment=PYTHONUNBUFFERED=1`: `print()` の出力が遅延せず `journalctl` にリアルタイム表示。

---

### 2. 自動起動の有効化と起動

手動で起動した `iot_client.py` が残っていると `client-id` (`led-device-01`) が重複するため、先に停止してからサービスを有効化する。

```bash
# 手動起動中のプロセスがあれば停止
pkill -f iot_client.py || true

# systemd へ反映・自動起動ON・即時起動
sudo systemctl daemon-reload
sudo systemctl enable led-iot.service
sudo systemctl start led-iot.service
```

---

### 3. 状態・ログ確認

```bash
# ステータス確認
sudo systemctl status led-iot.service

# リアルタイムログ確認（Ctrl+C で抜ける）
sudo journalctl -u led-iot.service -f
```

`Subscribed. Waiting for commands...` までログに出れば正常です。あとは `sudo reboot` して再起動後も同じ状態になるか確認。


