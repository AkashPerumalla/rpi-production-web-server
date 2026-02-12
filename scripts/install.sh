#!/bin/bash

sudo apt update
sudo apt install nginx python3-venv python3-pip ufw -y

sudo ufw allow 22/tcp
sudo ufw allow 'Nginx Full'
sudo ufw enable
