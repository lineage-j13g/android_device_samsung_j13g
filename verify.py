#!/usr/bin/env python3
"""Check j13g source integration from a synced tree, without running a ROM build."""
from pathlib import Path
import re
import xml.etree.ElementTree as ET

device = Path(__file__).resolve().parent
top = device.parents[2]

def check(condition, message):
    if not condition:
        raise SystemExit(message)

for xml in device.rglob("*.xml"):
    ET.parse(str(xml))
for project in ET.parse(str(device / "j13g.xml")).findall("project"):
    path = project.get("path")
    check((top / path).is_dir(), "Missing project " + path)

board = (device / "BoardConfig.mk").read_text()
kernel = top / "kernel/samsung/j13g"
config = re.search(r"^TARGET_KERNEL_CONFIG := (\S+)", board, re.M).group(1)
defconfig = (kernel / "arch/arm/configs" / config).read_text()
for symbol in ["MACH_J13G=y", "NR_CPUS=2", "MALI_VER_R4P1=y", "ZRAM=y", "FUSE_FS=y",
               "BCM4343=y", "TOUCHSCREEN_BT432_TS=y"]:
    check("CONFIG_" + symbol in defconfig.splitlines(), "Check " + symbol)

common = top / "device/samsung/scx35-common"
check("j13g" in (common / "Android.mk").read_text(), "Run apply-patches.sh")
power = (common / "power/power_scx35.c").read_text()
check("boostpulse_open(samsung_pwr);" in power and
      'CPUFREQ_SYSFS_PATH "interactive/boostpulse"' in power and
      "-DJ13G_INTERACTION_BOOST" in (common / "power/Android.mk").read_text() and
      "chown system system /sys/devices/system/cpu/cpufreq/interactive/boostpulse" in
      (device / "rootdir/init.j13g.rc").read_text(), "Missing J1 interaction boost patch")
check("BOARD_J13G" in (common / "init/init_sec.cpp").read_text(), "Missing J1 init guard")
check("ro.telephony.ril.socket_name" in
      (top / "frameworks/opt/telephony/src/java/com/android/internal/telephony/RIL.java").read_text(),
      "Missing RIL patch")
check("choice" not in (kernel / "drivers/gpu/mali400/Kconfig").read_text().splitlines(),
      "Missing Mali patch")

ion = (top / "hardware/sprd/libion_sprd/scx15/Android.mk").read_text()
check("ln -sf $(LOCAL_MODULE).so $(TARGET_OUT_SHARED_LIBRARIES)/libion.so" in ion,
      "Missing SPRD ION install fix")
check("ARRAY_SIZE(type_text)" in (kernel / "drivers/power/power_supply_sysfs.c").read_text(),
      "Missing power supply mapping fix")

destinations = set()
for name in ["j13g", "scx30g-common"]:
    mk = top / "vendor/samsung" / name / (name + "-vendor-blobs.mk")
    pairs = re.findall(r"(vendor/[^\s:]+):(system/\S+)", mk.read_text())
    check(pairs, "Empty copy list in " + str(mk))
    for src, dst in pairs:
        check((top / src).is_file(), "Missing blob " + src)
        check(dst not in destinations, "Duplicate vendor destination " + dst)
        destinations.add(dst)
for path in re.findall(r'"(/system/[^"]+)"', board):
    check(path[1:] in destinations, "Missing Wi-Fi file " + path)

product = (device / "j13g.mk").read_text()
check("ro.sys.sdcardfs=false" in product, "Expected FUSE emulated storage")
for path in re.findall(r"\$\(LOCAL_PATH\)/([^\s:]+):system/", product):
    check((device / path).is_file(), "Missing input file " + path)
for path in re.findall(r"^import /(\S+)", (device / "rootdir/init.sc8830.rc").read_text(), re.M):
    check(any((root / "rootdir" / path).is_file() for root in (device, common)),
          "Missing init import " + path)
mounts = {}
for line in (device / "rootdir/fstab.sc8830").read_text().splitlines():
    if line and not line.startswith("#"):
        fields = line.split()
        check(len(fields) == 5, "Invalid fstab entry " + line)
        mounts[fields[1]] = fields[0].split("/")[-1]
for mount, label in {"/system": "system", "/data": "userdata", "/cache": "CSC",
                     "/boot": "KERNEL", "/recovery": "RECOVERY", "/efs": "efs"}.items():
    check(mounts.get(mount) == label, "Check fstab for " + mount)
print("Checked J1 sources, patches, fstab and {} vendor destinations.".format(len(destinations)))
