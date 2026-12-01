#include "hw/turret.h"

#include <algorithm>
#include <atomic>
#include <cstdint>

#include "driver/ledc.h"
#include "esp_err.h"
#include "esp_log.h"
#include "esp_timer.h"
#include "hal/ledc_types.h"
#include "hw/pins.h"

namespace {

constexpr const char* TAG = "hw::turret";

constexpr ledc_mode_t LEDC_SpeedMode = LEDC_LOW_SPEED_MODE;
constexpr ledc_timer_t LEDC_Timer = LEDC_TIMER_2;
constexpr ledc_channel_t LEDC_Channel = LEDC_CHANNEL_2;
constexpr ledc_timer_bit_t LEDC_DutyBits = LEDC_TIMER_14_BIT;

// The angle the servo turns to depends on the width of the pulse of each period.
constexpr uint32_t Servo_Hz = 50;
constexpr uint32_t Servo_PeriodUs = 1'000'000 / Servo_Hz;
constexpr int32_t Servo_CenterUs = 1500;    // Points straight ahead
constexpr int32_t Servo_MaxOffsetUs = 1000; // Turns 90 degrees from the center
constexpr int32_t Servo_MaxDegPerS = 600;
constexpr int32_t Servo_MaxStepDeg = Servo_MaxDegPerS / Servo_Hz;

std::atomic<int8_t> s_target_angle{0};
int8_t s_curr_angle = 0;

uint32_t to_duty(int8_t angle) {
    int32_t offset_us = -angle * Servo_MaxOffsetUs / 90;
    auto pulse_us = static_cast<uint32_t>(Servo_CenterUs + offset_us);
    return pulse_us * (1U << LEDC_DutyBits) / Servo_PeriodUs;
}

void step_handler(void* arg) {
    (void)arg;

    int32_t gap = s_target_angle - s_curr_angle;
    if (gap == 0) {
        return;
    }

    // Each step move half the gap to create a smoother movement.
    // But at least move 1 deg, otherwise we will never reach the target.
    int32_t step = gap / 2;
    if (step == 0) {
        step = gap;
    }

    step = std::clamp<int32_t>(step, -Servo_MaxStepDeg, Servo_MaxStepDeg);
    s_curr_angle = static_cast<int8_t>(s_curr_angle + step);
    ESP_ERROR_CHECK(ledc_set_duty(LEDC_SpeedMode, LEDC_Channel, to_duty(s_curr_angle)));
    ESP_ERROR_CHECK(ledc_update_duty(LEDC_SpeedMode, LEDC_Channel));
}

} // namespace

void hw::turret::start() {
    ledc_timer_config_t timer = {};
    timer.speed_mode = LEDC_SpeedMode;
    timer.duty_resolution = LEDC_DutyBits;
    timer.timer_num = LEDC_Timer;
    timer.freq_hz = Servo_Hz;
    // Ensure all LEDC timers share the same clock source
    timer.clk_cfg = LEDC_USE_APB_CLK;
    ESP_ERROR_CHECK(ledc_timer_config(&timer));

    ledc_channel_config_t channel = {};
    channel.gpio_num = hw::pins::Turret;
    channel.speed_mode = LEDC_SpeedMode;
    channel.channel = LEDC_Channel;
    channel.timer_sel = LEDC_Timer;
    channel.duty = to_duty(s_curr_angle);
    ESP_ERROR_CHECK(ledc_channel_config(&channel));

    esp_timer_create_args_t step_args = {};
    step_args.callback = step_handler;
    step_args.name = "turret_step";
    esp_timer_handle_t step_timer;
    ESP_ERROR_CHECK(esp_timer_create(&step_args, &step_timer));
    ESP_ERROR_CHECK(esp_timer_start_periodic(step_timer, Servo_PeriodUs));

    ESP_LOGI(TAG, "turret started");
}

void hw::turret::set(int8_t angle) {
    angle = std::clamp<int8_t>(angle, -90, 90);
    if (angle == s_target_angle) {
        return;
    }
    s_target_angle = angle;
    ESP_LOGD(TAG, "angle %d", angle);
}
