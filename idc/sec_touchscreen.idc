# Samsung Galaxy J1 (j13g): Zinitix BT432 touch panel.
# IDC files are matched by input device name, so this must be named after
# the kernel's "sec_touchscreen" (a "zinitix_bt432.idc" would never load).
# The panel reports 0..479 x 0..799, i.e. display coordinates.
touch.deviceType = touchScreen
touch.orientationAware = 1
device.internal = 1

touch.size.calibration = diameter
touch.size.scale = 10
touch.size.bias = 0
touch.size.isSummed = 0
touch.pressure.calibration = amplitude
touch.pressure.scale = 0.005
touch.orientation.calibration = none
