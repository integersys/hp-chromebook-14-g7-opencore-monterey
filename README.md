# macOS Monterey OpenCore EFI for the HP Chromebook 14 G7
OpenCore EFI configuration to get macOS Monterey to boot & install on your HP Chromebook 14 G7.

<div align="center">
  <table>
    <tr>
      <td align="center" valign="top">
        <img width="900" src="https://github.com/user-attachments/assets/a6263d2d-cf35-44d9-b957-3e956b6963bf" />
      </td>
    </tr>
  </table>
</div>

## Hardware

| Component | Details |
|---|---|
| **Model** | HP Chromebook 14 G7, Google board name Drawman |
| **Processor** | Intel Celeron N5100 Jasper Lake, 4 cores |
| **Memory** | 8 GB LPDDR4|
| **Graphics** | Intel UHD Graphics, Jasper Lake (`8086:4E61`) |
| **Internal storage** | 32 GB eMMC, controller `8086:4DC4` |
| **Wi-Fi** | Intel CNVi Wi-Fi (`8086:4DF0`) |
| **Bluetooth** | Intel (`8087:0026`) |
| **Sound** | Intel Jasper Lake audio DSP (`8086:4DC8`) |
| **Webcam** | HP True Vision HD Camera (`0408:5471`, USB) |
| **Touchpad** | ELAN I2C touchpad (`ELAN0000`) |
| **Keyboard** | Built-in PS/2 keyboard |
| **Firmware** | MrChromebox UEFI, version 2609.1 |
| **macOS** | Monterey 12.7.6 |
| **Bootloader** | OpenCore 1.0.8, Mac model `MacBookAir9,1` |

## What works

- Starting and running macOS from a USB flash drive
- Starting and running macOS from the internal eMMC
- All 4 processor cores
- Wi-Fi
- Bluetooth
- Battery status and info
- Processor temperature info
- Built-in keyboard
- Built-in touchpad

## What doesn't work

- Graphics acceleration
- Built-in speakers, headphone jack and microphone
- Screen brightness control
- SD card slot
- Sleep and wake
- Webcam

---

# Installation guide

There are two separate guides. Follow only the one for your Chromebook's internal storage (eMMC):

| Your eMMC | Guide | Flash drive you need |
|---|---|---|
| **64 GB or larger** | [Guide for 64 GB or larger](#guide-for-64-gb-or-larger-emmc) | 16 GB or larger |
| **32 GB** | [Guide for 32 GB](#guide-for-32-gb-emmc) | 64 GB or larger |

**Warning:** both guides erase the flash drive and everything on the Chromebook's internal storage, including your operating system. Back up your files first.

---

# Guide for 64 GB or larger eMMC

You put the macOS Monterey installer on a flash drive, start the Chromebook from it and install macOS directly on the eMMC.

If the macOS Monterey installer fails at any point, follow the [32 GB guide](#guide-for-32-gb-emmc) instead. It works for larger eMMCs too.

**You need:**

- The Chromebook with [MrChromebox UEFI Full ROM firmware](https://docs.mrchromebox.tech/docs/getting-started.html).
- A Windows PC with about 15 GB of free space
- A USB flash drive of 16 GB or larger

## Step 1: Download macOS Monterey

[macos-iso-builder](https://github.com/LongQT-sea/macos-iso-builder) by LongQT-sea downloads macOS from Apple's servers and turns it into an image file. It runs on GitHub, so you don't need a Mac.

1. Sign in to GitHub, open the project, then click **Star** and **Fork**.
2. In your fork, open **Actions** and enable the workflows.
3. Choose **Build Full Installer ISO/DMG image**, then **Run workflow**.
4. Choose **Monterey** and the **dmg** format. Don't choose `iso`.
5. When it's finished, reload the page and download the file under **Artifacts** to your **Downloads** folder.

You now have `macOS_Monterey_12.7.6.dmg.img`, a file of about 14 GB. It's a complete copy of the macOS Monterey installer. The name can be slightly different for you.

## Step 2: Prepare the EFI folder

The `EFI` folder in this repository contains OpenCore and the drivers that start macOS on this Chromebook. Its serial numbers are only samples, so you need to create your own. Every real Mac has unique serial numbers, and just the same, OpenCore Projects also need unique serial numbers.

1. On this repository's page, click **Code > Download ZIP** and extract the file.
2. Copy the `EFI` folder from it to your **Downloads** folder.
3. Open [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS), click **Code > Download ZIP** and extract that file too.
4. In the extracted folder, open `GenSMBIOS.bat`. If it says Python isn't installed, let it install Python.
5. Type `1` and press Enter. This downloads MacSerial, the tool that creates the serial numbers. When it's done, you return to the menu.
6. Type `2` and press Enter. Drag the file `Downloads\EFI\OC\config.plist` into the window and press Enter.
7. Check that line 7 of the menu says **Enabled**. If it says **Disabled**, type `7` and press Enter.
8. Type `3` and press Enter. Then type `MacBookAir9,1` and press Enter.

GenSMBIOS shows the new serial numbers and saves them in `config.plist` by itself. You don't have to copy anything. Type `Q` to close it. 

## Step 3: Write macOS Monterey to the flash drive

**Warning:** this erases the whole flash drive.

1. Download and open [Rufus](https://rufus.ie).
2. Under **Device**, choose the flash drive. Check its name and size.
3. Click **SELECT** and choose `macOS_Monterey_12.7.6.dmg.img` from your **Downloads** folder.
4. Click **START**. If Rufus asks how to write the image, choose **DD Image mode**.
5. If Windows offers to format the drive afterwards, choose **Cancel**. Windows can't read macOS drives.

## Step 4: Copy the EFI folder to the flash drive

In step 3, Rufus created two partitions on the flash drive, because both are part of `macOS_Monterey_12.7.6.dmg.img`: a large one with macOS Monterey, and a small one of 200 MB called the EFI partition. Windows hides the small one.

The Chromebook looks in the EFI partition, but OpenCore isn't there yet. In this step, you copy the `EFI` folder from step 2 into it.

1. Unplug the flash drive and plug it in again.
2. Right-click the Start button and choose **Terminal (Admin)**.
3. List the USB drives and note the **Number** of your flash drive.

   ```powershell
   Get-Disk | Where-Object BusType -eq USB
   ```

4. Save that number. Replace `N` with it.

   ```powershell
   $n = N
   ```

5. Format the EFI partition and give it the drive letter S. The other partition, with macOS Monterey on it, stays as it is.

   ```powershell
   Get-Disk -Number $n | Where-Object BusType -eq USB | Get-Partition | Where-Object PartitionNumber -eq 1 | Format-Volume -FileSystem FAT32 -NewFileSystemLabel EFI
   Get-Disk -Number $n | Where-Object BusType -eq USB | Get-Partition | Where-Object PartitionNumber -eq 1 | Set-Partition -NewDriveLetter S
   ```

6. Copy the `EFI` folder to it and check the result.

   ```powershell
   Copy-Item -Recurse "$HOME\Downloads\EFI" S:\
   dir S:\EFI
   ```

   It should show `BOOT` and `OC`.

7. Eject the flash drive in Windows and unplug it.

## Step 5: Install macOS on the eMMC

1. Plug the flash drive into the Chromebook, turn it on, press **Esc** for the boot menu and choose the USB drive.
2. In the OpenCore menu, choose **Install macOS Monterey**.
3. Open **Utilities > Terminal** and find the internal eMMC. It's marked `internal, physical`.

   ```bash
   diskutil list
   ```

4. Erase it. Replace `diskN` with the internal eMMC.

   ```bash
   diskutil eraseDisk APFS Monterey GPT diskN
   ```

5. Close Terminal, choose **Install macOS Monterey** and select `Monterey`.
6. The Chromebook restarts several times. Each time, choose **macOS Installer** in the OpenCore menu. When that entry is gone, choose **Monterey**.
7. Finish the macOS setup and open Terminal. Run `diskutil list` again, because the numbers can change.
8. Copy the EFI so the Chromebook can start without the USB drive. Replace `diskU` with the USB drive and `diskN` with the internal eMMC.

   ```bash
   mkdir /tmp/usb /tmp/emmc
   sudo mount -t msdos /dev/diskUs1 /tmp/usb
   sudo mount -t msdos /dev/diskNs1 /tmp/emmc
   sudo cp -R /tmp/usb/EFI /tmp/emmc/
   ls /tmp/emmc/EFI
   ```

   The last command should show `BOOT` and `OC`.

9. Shut down, remove the USB drive, turn on the Chromebook, press **Esc** and choose the internal eMMC.
10. Enjoy your Monterey experience on the Chromebook.

---

# Guide for 32 GB eMMC

With a 32 GB eMMC, macOS is installed on your PC in QEMU, not on the Chromebook. The installer requires at least 35 GB of free space, so it refused to install on my 32 GB eMMC. This workaround gets around that. After the QEMU Monterey install, you write the fully installed macOS drive from your PC to a flash drive, start the Chromebook from it, and copy macOS from the flash drive to the eMMC. This works because only the installer needs 35 GB, but the finished macOS takes up about 21 GB, so it fits on the eMMC. Installing directly from the Chromebook onto a flash drive didn't work either, because the installer froze partway through. Installing in QEMU avoids both problems.

**You need:**

- The Chromebook with [MrChromebox UEFI Full ROM firmware](https://docs.mrchromebox.tech/docs/getting-started.html). 
- A PC with Windows 11 or Ubuntu and about 60 GB of free space
- A USB flash drive of 64 GB or larger

## Step 1: Download macOS Monterey

[macos-iso-builder](https://github.com/LongQT-sea/macos-iso-builder) by LongQT-sea downloads macOS from Apple's servers and turns it into an image file. It runs on GitHub, so you don't need a Mac.

1. Sign in to GitHub, open the project, then click **Star** and **Fork**.
2. In your fork, open **Actions** and enable the workflows.
3. Choose **Build Full Installer ISO/DMG image**, then **Run workflow**.
4. Choose **Monterey** and the **dmg** format. Don't choose `iso`.
5. When it's finished, reload the page and download the file under **Artifacts** to your **Downloads** folder.

You now have `macOS_Monterey_12.7.6.dmg.img`, a file of about 14 GB. It's a complete copy of the macOS Monterey installer. The name can be slightly different for you.

## Step 2: Prepare the EFI folder

The `EFI` folder in this repository contains OpenCore and the drivers that start macOS on this Chromebook. Its serial numbers are only samples, so you need to create your own. Every real Mac has unique serial numbers, and just the same, OpenCore projects also need unique serial numbers. 

1. On this repository's page, click **Code > Download ZIP** and extract the file.
2. Copy the `EFI` folder from it to your **Downloads** folder.
3. Open [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS), click **Code > Download ZIP** and extract that file too.
4. In the extracted folder, open `GenSMBIOS.bat`. If it says Python isn't installed, let it install Python.
5. Type `1` and press Enter. This downloads MacSerial, the tool that creates the serial numbers. When it's done, you return to the menu.
6. Type `2` and press Enter. Drag the file `Downloads\EFI\OC\config.plist` into the window and press Enter.
7. Check that line 7 of the menu says **Enabled**. If it says **Disabled**, type `7` and press Enter.
8. Type `3` and press Enter. Then type `MacBookAir9,1` and press Enter.

GenSMBIOS shows the new serial numbers and saves them in `config.plist` by itself. You don't have to copy anything. Type `Q` to close it.

## Step 3: Install Ubuntu on Windows (WSL)

Skip this if your PC already has WSL or boots Ubuntu. If you're using a different Linux distro, then edit the commands to how your distro supports them.

macOS is installed in QEMU, a program that runs a virtual computer. This guide uses QEMU in Linux. WSL (Windows Subsystem for Linux) lets you run Linux programs in an Ubuntu window inside Windows 11, without changing your Windows installation.

1. Right-click the Start button, choose **Terminal (Admin)** and run this command.

   ```powershell
   wsl --install -d Ubuntu
   ```

2. Restart the PC if it asks you to.
3. Open **Ubuntu** from the Start menu. The first time, it asks you to create a username and password. The password stays invisible while you type it. Remember your created password, because it will be required for commands that start with `sudo`.

If it says virtualization isn't enabled, turn on **Intel VT-x** or **AMD SVM** in the PC's BIOS.

Type the commands in steps 4 to 8 in this exact Ubuntu window, unless the step says to use the Terminal in macOS.

## Step 4: Install QEMU and the other tools

The first command updates Ubuntu's list of available programs, and the second one installs them:

```bash
sudo apt update
sudo apt install qemu-system-x86 ovmf gdisk dosfstools python3
```

| Tool | What it's for |
|---|---|
| `qemu-system-x86` | QEMU, the program that runs the virtual machine |
| `ovmf` | The UEFI firmware (BIOS) for the virtual machine |
| `gdisk` | Creates and repairs partition tables. The command is called `sgdisk`. |
| `dosfstools` | Formats the EFI partition as FAT32 |
| `python3` | Runs the script that makes the EFI for the virtual machine |

Then allow your Ubuntu user to use the PC's hardware virtualization. Without it, QEMU is far too slow:

```bash
sudo usermod -aG kvm $USER
```

Close the Ubuntu window, run `wsl --shutdown` in the Windows Terminal and open Ubuntu again. If your PC runs Ubuntu directly, sign out and in again instead.

Then check that this shows a file, not an error.

```bash
ls -l /dev/kvm
```

## Step 5: Copy the files into Ubuntu

QEMU runs inside Ubuntu, so it needs the macOS Monterey file and the `EFI` folder there. Reading them from the Windows drive directly would make the install much slower.

1. Make a folder called `monterey` in Ubuntu and go to it.

   ```bash
   mkdir ~/monterey
   cd ~/monterey
   ```

2. Run the commands below. They move `macOS_Monterey_12.7.6.dmg.img` into this folder, automatically rename it to `monterey-installer.img`, and copy the `EFI` folder. Before you run them, replace `YOUR_NAME` with the name of your folder in `C:\Users`.

   ```bash
   mv "/mnt/c/Users/YOUR_NAME/Downloads/macOS_Monterey_12.7.6.dmg.img" monterey-installer.img
   cp -r "/mnt/c/Users/YOUR_NAME/Downloads/EFI" .
   ```

3. Check that `ls` shows `EFI` and `monterey-installer.img`.

   ```bash
   ls
   ```

You can also open this folder in File Explorer, under **Linux > Ubuntu > home > your username > monterey**.

## Step 6: Prepare the virtual machine

The virtual machine needs three small script files. For each one, copy the **whole** block, from `cat` to the last `EOF`, paste it into the Ubuntu window with a right-click and press Enter. This creates the file.

**1. `add-efi.sh`** copies an EFI folder onto the EFI partition of a virtual drive.

```bash
cat > add-efi.sh << 'EOF'
set -e
loop=$(sudo losetup --show -fP "$1")
sudo mkfs.vfat -F 32 -n EFI ${loop}p1
mkdir -p mnt
sudo mount ${loop}p1 mnt
sudo cp -r "$2" mnt/EFI
sudo umount mnt
sudo losetup -d $loop
EOF
```

**2. `make-vm-efi.py`** makes a changed copy of the `EFI` folder, called `EFI-vm`. The virtual machine needs its own version, because the original only suits the Chromebook.

```bash
cat > make-vm-efi.py << 'EOF'
import pathlib, plistlib, shutil
shutil.copytree("EFI", "EFI-vm")
oc = pathlib.Path("EFI-vm/OC")
p = oc / "config.plist"
c = plistlib.loads(p.read_bytes())
keep = ["Lilu.kext", "VirtualSMC.kext"]
for k in ("Add", "Delete", "Patch"):
    c["ACPI"][k] = []
c["Kernel"]["Add"] = [k for k in c["Kernel"]["Add"] if k["BundlePath"] in keep]
c["Kernel"]["Patch"] = []
c["Kernel"]["Quirks"]["ThirdPartyDrives"] = False
c["Misc"]["Tools"] = []
c["DeviceProperties"]["Add"] = {}
c["PlatformInfo"]["Generic"]["SystemProductName"] = "iMac19,1"
c["NVRAM"]["Add"]["7C436110-AB2A-4BBB-A880-FE41995C9F82"]["boot-args"] = "-v keepsyms=1"
p.write_bytes(plistlib.dumps(c, sort_keys=False))
for f in (oc / "Kexts").iterdir():
    if f.name not in keep:
        shutil.rmtree(f)
EOF
```

**3. `start-vm.sh`** starts the virtual machine.

```bash
cat > start-vm.sh << 'EOF'
qemu-system-x86_64 -name monterey -machine q35,accel=kvm -m 5G -smp 4,cores=4,threads=1,sockets=1 \
  -cpu Skylake-Client,-hle,-rtm,kvm=on,vendor=GenuineIntel,+invtsc,vmware-cpuid-freq=on \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd \
  -drive if=pflash,format=raw,file=vars.fd \
  -device ich9-ahci,id=sata \
  -drive id=efi,if=none,format=raw,file=vm-efi.img -device ide-hd,bus=sata.0,drive=efi,bootindex=1 \
  -drive id=mac,if=none,format=raw,file=macos.img -device ide-hd,bus=sata.1,drive=mac \
  -drive id=inst,if=none,format=raw,snapshot=on,file=monterey-installer.img -device ide-hd,bus=sata.2,drive=inst \
  -device qemu-xhci -device usb-kbd -device usb-tablet -nic none \
  -global ICH9-LPC.disable_s3=1 -device vmware-svga -display gtk
EOF
```

Now use the first two scripts to make a small virtual drive that starts the virtual machine:

```bash
python3 make-vm-efi.py
truncate -s 128M vm-efi.img
sgdisk -n 1:2048:0 -t 1:EF00 vm-efi.img
bash add-efi.sh vm-efi.img EFI-vm
```

Then make `macos.img`, the empty virtual drive that macOS will be installed on, and a file for the virtual machine's BIOS settings:

```bash
truncate -s 40G macos.img
cp /usr/share/OVMF/OVMF_VARS_4M.fd vars.fd
```

## Step 7: Install macOS in the virtual machine

Start the virtual machine. 

```bash
bash start-vm.sh
```

Do the rest in the virtual machine's window:

1. In the OpenCore menu, choose **Install macOS Monterey**.
2. Open **Utilities > Terminal** and find the empty drive of about 43 GB.

   ```bash
   diskutil list
   ```

3. Erase it. Replace `diskX` with that drive.

   ```bash
   diskutil eraseDisk APFS Monterey GPT diskX
   ```

4. Close Terminal, choose **Install macOS Monterey** and select `Monterey`.
5. The virtual machine restarts several times. Each time, choose **macOS Installer**. When that entry is gone, choose **Monterey**.
6. When the country selection screen appears, the installation is finished. Don't create an account. Press **Command + Q** (the Windows key on a PC keyboard) and choose **Shut Down**.

## Step 8: Copy the finished macOS to the flash drive

`macos.img` now contains the fully installed macOS. Add the Chromebook's `EFI` folder to it, so the Chromebook can start from it:

```bash
cd ~/monterey
bash add-efi.sh macos.img EFI
```

Then write `macos.img` to the flash drive. It's about 43 GB, so it may take some time.

**Warning:** this erases the whole flash drive.

**On Windows:**

1. Download and open [Rufus](https://rufus.ie).
2. Under **Device**, choose the flash drive. Check its name and size.
3. Click **SELECT** and choose `macos.img` from **Linux > Ubuntu > home > your username > monterey**. If Rufus can't open it there, copy the file to your Downloads folder first, which needs another 43 GB of space.
4. Click **START**. If Rufus asks how to write the image, choose **DD Image mode**.
5. If Windows offers to format the drive afterwards, choose **Cancel**. Windows can't read macOS drives.

**If your PC runs Ubuntu directly:**

1. Run `lsblk` to list all drives, and find the flash drive by its size. It has a name like `sdb`.
2. Replace `sdX` in both commands with that name.

   ```bash
   sudo dd if=macos.img of=/dev/sdX bs=4M status=progress conv=fsync
   sudo sgdisk -e /dev/sdX
   ```

   `dd` copies the image to the flash drive and shows the progress. `sgdisk -e` then adjusts the partition table to the flash drive's real size.

The flash drive doesn't need the macOS installer. It starts macOS directly and has its own Recovery, which you use in step 10.

## Step 9: Start macOS from the flash drive

1. Plug the flash drive into the Chromebook, turn it on, press **Esc** and choose the USB drive.
2. In the OpenCore menu, choose **Monterey**.
3. Finish the macOS setup.

You can keep using macOS from the flash drive, or continue with step 10.

## Step 10: Copy macOS from the flash drive to the eMMC

**Warning:** this erases everything on the internal storage of your Chromebook.

- This leaves about 9 GB of free space.
- Turn off FileVault first if you turned it on.
- Plug in the charger since this may take a while.

1. Start from the flash drive and choose **Recovery** in the OpenCore menu.
2. Open **Utilities > Terminal** and list the drives.

   ```bash
   diskutil list
   ```

3. Write down two names. They can be different from the ones you saw in macOS, so always check them in Recovery.

   | Placeholder | Which drive |
   |---|---|
   | `diskN` | The internal eMMC: `internal, physical`, about 31.3 GB |
   | `diskU` | The flash drive: `external, physical` |

4. Check `diskN` again, then erase it. Replace `diskN` with the internal eMMC.

   ```bash
   diskutil eraseDisk APFS Internal GPT diskN
   ```

5. Copy macOS. This command has no placeholders.

   ```bash
   asr restore --source /Volumes/Monterey --target /Volumes/Internal --erase --noprompt
   ```

   If it can't find `/Volumes/Monterey`, run `diskutil mount Monterey` and try again.

   The progress can stay at one number, such as 90, for a long time. To check that it's still working, press **Command + N** and run this in the new window. The number for the internal eMMC should keep growing.

   ```bash
   while true; do diskutil apfs list | grep "In Use By"; echo; sleep 60; done
   ```

6. Copy the EFI. Replace `diskU` and `diskN`, but keep the `s1` after them.

   ```bash
   mkdir /tmp/usb /tmp/emmc
   mount_msdos /dev/diskUs1 /tmp/usb
   mount_msdos /dev/diskNs1 /tmp/emmc
   cp -R /tmp/usb/EFI /tmp/emmc/
   ls /tmp/emmc/EFI
   ```

   The last command should show `BOOT` and `OC`.

7. Shut down.

   ```bash
   shutdown -h now
   ```

8. Remove the flash drive, turn on the Chromebook, press **Esc**, choose the internal eMMC, then choose **Monterey**.
9. Enjoy your Monterey experience on the Chromebook.

**If the Chromebook doesn't start from the eMMC:** the flash drive still has a working macOS on it, so nothing is lost. Plug it back in, turn on the Chromebook, press **Esc** and choose the USB drive. Then repeat step 10 from the beginning, which erases the eMMC and copies macOS to it again. 

## Credits

- [Acidanthera](https://github.com/acidanthera) for [OpenCore](https://github.com/acidanthera/OpenCorePkg), [Lilu](https://github.com/acidanthera/Lilu), [VirtualSMC](https://github.com/acidanthera/VirtualSMC), [WhateverGreen](https://github.com/acidanthera/WhateverGreen), [VoodooPS2](https://github.com/acidanthera/VoodooPS2), [EmeraldSDHC](https://github.com/acidanthera/EmeraldSDHC) and [BlueToolFixup](https://github.com/acidanthera/BrcmPatchRAM)
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) for the touchpad drivers
- [OpenIntelWireless](https://github.com/OpenIntelWireless) for the [Wi-Fi](https://github.com/OpenIntelWireless/itlwm) and [Bluetooth](https://github.com/OpenIntelWireless/IntelBluetoothFirmware) drivers
- [corpnewt](https://github.com/corpnewt/GenSMBIOS) for GenSMBIOS

<sub>Fun fact: this entire readme was made on the macOS Monterey install described above!</sub>
