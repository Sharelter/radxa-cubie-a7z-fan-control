# Radxa Cubie A7Z PWM Fan Control

Automatically controls PWM fan speed based on CPU temperature for the Radxa Cubie A7Z board.

## Features

- Temperature-based automatic fan speed control
- Configurable temperature thresholds
- Systemd service integration
- Automatic startup on boot

## Installation

### From Debian Package

```bash
# Install the package
sudo dpkg -i radxa-cubie-a7z-fan-control_1.0.0_all.deb
```

### Manual Installation

```bash
# Copy the script and service
sudo cp fan-control.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/fan-control.sh
sudo cp fan-control.service /etc/systemd/system/

# Enable and start the service
sudo systemctl daemon-reload
sudo systemctl enable fan-control.service
sudo systemctl start fan-control.service
```

## Configuration

Edit `/usr/local/bin/fan-control.sh` to adjust temperature thresholds:

```bash
# Temperature thresholds (in millidegrees Celsius)
TEMP_MIN=40000      # 40°C - fan starts
TEMP_MAX=75000      # 75°C - full speed
TEMP_STOP=35000     # 35°C - fan stops

# PWM range
PWM_MIN=32          # Minimum fan speed (non-zero)
PWM_MAX=255         # Maximum fan speed
```

## Checking Status

```bash
# View service status
sudo systemctl status fan-control.service

# View fan control logs
sudo journalctl -u fan-control.service -f
```

## Uninstall

```bash
# If installed from package
sudo dpkg -r radxa-cubie-a7z-fan-control

# If manually installed
sudo systemctl stop fan-control.service
sudo systemctl disable fan-control.service
sudo rm /usr/local/bin/fan-control.sh
sudo rm /etc/systemd/system/fan-control.service
sudo systemctl daemon-reload
```

## Hardware

- PWM Fan: `/sys/class/hwmon/hwmon9/pwm1`
- Temperature Sensor: `/sys/class/hwmon/hwmon0/temp1_input` (CPU temperature)
