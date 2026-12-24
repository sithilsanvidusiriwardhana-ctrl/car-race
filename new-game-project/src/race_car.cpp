#include "race_car.h"
#include <godot_cpp/classes/input.hpp>

using namespace godot;

void Racecar::_bind_methods() {
}

void Racecar::_ready() {
    set_physics_process(true);
}

void Racecar::_physics_process(double) {
    Input *input = Input::get_singleton();

    double throttle = input->get_action_strength(StringName("accelerate"));
    double braking = input->get_action_strength(StringName("brake"));
    double steering = input->get_action_strength(StringName("steer_right"))
                    - input->get_action_strength(StringName("steer_left"));

    set_engine_force(throttle * engine_power);
    set_brake(braking * brake_power);
    set_steering(steering * steering_limit);
}