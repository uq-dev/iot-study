#!/usr/bin/env bash
# stop script on error
set -e

# Check for python 3
if ! python3 --version > /dev/null 2>&1; then
  printf "\nERROR: python3 must be installed.\n"
  exit 1
fi

# 仮想環境(venv)が存在しない場合は作成
if [ ! -d "./venv" ]; then
  printf "\nCreating python virtual environment (venv)...\n"
  # python3-venv が未インストールの場合はエラーメッセージを表示して終了
  python3 -m venv venv || {
    printf "\nERROR: Failed to create venv. Please run 'sudo apt install python3-venv' first.\n"
    exit 1
  }
fi

# 仮想環境をアクティベート
. venv/bin/activate

# Check to see if root CA file exists, download if not
if [ ! -f ./root-CA.crt ]; then
  printf "\nDownloading AWS IoT Root CA certificate from AWS...\n"
  curl https://www.amazontrust.com/repository/AmazonRootCA1.pem > root-CA.crt
fi

# Check to see if AWS Device SDK for Python exists, download if not
if [ ! -d ./aws-iot-device-sdk-python-v2 ]; then
  printf "\nCloning the AWS SDK...\n"
  git clone https://github.com/aws/aws-iot-device-sdk-python-v2.git --recursive
fi

# Check to see if AWS Device SDK for Python is already installed in venv, install if not
if ! python3 -c "import awsiot" > /dev/null 2>&1; then
  printf "\nInstalling AWS SDK in venv...\n"
  python3 -m pip install ./aws-iot-device-sdk-python-v2
  result=$?
  if [ $result -ne 0 ]; then
    printf "\nERROR: Failed to install SDK.\n"
    exit $result
  fi
fi

# Check to see if pigpio is already installed in venv, install if not
if ! python3 -c "import pigpio" > /dev/null 2>&1; then
  printf "\nInstalling pigpio in venv...\n"
  python3 -m pip install pigpio || {
    printf "\nERROR: Failed to install pigpio.\n"
    exit 1
  }
fi

# -----------------------------------------------------------------------------
# 実際の実行スクリプト。本来の iot_client.py を実行したい場合は、
# ここを python3 iot_client.py --endpoint ... などに書き換えてください。
# -----------------------------------------------------------------------------
printf "\nRunning sample application (or iot_client.py) in venv...\n"
# python3 aws-iot-device-sdk-python-v2/samples/mqtt/mqtt5_x509.py --endpoint a2h99bg4ihl17v-ats.iot.ap-northeast-1.amazonaws.com --cert led-device-01.cert.pem --key led-device-01.private.key --client_id basicPubSub --topic sdk/test/python --count 0
python3 iot_client.py --endpoint a2h99bg4ihl17v-ats.iot.ap-northeast-1.amazonaws.com --cert led-device-01.cert.pem --key led-device-01.private.key --root-ca root-CA.crt --client-id led-device-01


