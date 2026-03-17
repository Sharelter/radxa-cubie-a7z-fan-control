#!/bin/bash
#
# Fan control script - adjusts PWM fan speed based on temperature
#

# Configuration
PWM_FAN="/sys/class/hwmon/hwmon9/pwm1"
# Use CPU temperature as primary sensor (can add more sensors if needed)
TEMP_SENSOR="/sys/class/hwmon/hwmon0/temp1_input"

# Temperature thresholds (in millidegrees Celsius)
TEMP_MIN=40000      # 40°C - fan starts
TEMP_MAX=75000     # 75°C - full speed
TEMP_STOP=35000    # 35°C - fan stops

# PWM range
PWM_MIN=32         # Minimum fan speed (non-zero)
PWM_MAX=255        # Maximum fan speed

# Check if files exist
if [[ ! -f "$PWM_FAN" ]]; then
    echo "Error: PWM fan file not found: $PWM_FAN" >&2
    exit 1
fi

if [[ ! -f "$TEMP_SENSOR" ]]; then
    echo "Error: Temperature sensor not found: $TEMP_SENSOR" >&2
    exit 1
fi

# Function to set fan speed
set_fan_speed() {
    local pwm=$1
    echo $pwm > "$PWM_FAN" 2>/dev/null
}

# Function to calculate PWM from temperature
calculate_pwm() {
    local temp=$1

    # Below stop temperature - fan off
    if [[ $temp -le $TEMP_STOP ]]; then
        echo 0
        return
    fi

    # Above max temperature - full speed
    if [[ $temp -ge $TEMP_MAX ]]; then
        echo $PWM_MAX
        return
    fi

    # Linear interpolation between min and max
    local range=$((TEMP_MAX - TEMP_MIN))
    local temp_range=$((temp - TEMP_MIN))
    local pwm_range=$((PWM_MAX - PWM_MIN))

    local pwm=$((PWM_MIN + (temp_range * pwm_range / range)))
    echo $pwm
}

# Main loop
while true; do
    # Read temperature (convert from millidegrees to degrees)
    temp=$(cat "$TEMP_SENSOR" 2>/dev/null)

    if [[ -z "$temp" ]]; then
        echo "Error: Could not read temperature" >&2
        sleep 5
        continue
    fi

    pwm=$(calculate_pwm $temp)
    set_fan_speed $pwm

    # Log each adjustment
    echo "$(date '+%Y-%m-%d %H:%M:%S'): Temp=$((temp/1000))°C -> PWM=$pwm"

    # Check every 10 seconds
    sleep 10
done
