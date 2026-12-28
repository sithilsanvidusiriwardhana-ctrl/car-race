// race_car.h
#include <godot_cpp/classes/vehicle_body3d.hpp>
#include <godot_cpp/core/class_db.hpp>

namespace godot {
class Racecar : public VehicleBody3D {
    GDCLASS(Racecar, VehicleBody3D)

protected:
    static void _bind_methods();

public:
    void _ready() override;
    void _physics_process(double delta) override;

private:
    double engine_power = 1200.0;
    double brake_power = 60.0;
    double steering_limit = 0.45;
};
}