@echo -off
map -r
set dwfound 0
for %n in 0 1 2 3 4 5 6 7 8 9 A B C D E F
  if exist FS%n:\EFI\OC\Tools\DRAWMAN-USB.tag then
    set dwfound 1
    FS%n:
    cd \EFI\OC\Tools
    if not exist DRAWMAN-UEFI-Logs then
      mkdir DRAWMAN-UEFI-Logs
    endif
    echo DRAWMAN UEFI diagnostic capture started > DRAWMAN-UEFI-Logs\status.txt
    echo Source: OpenShell on USB EFI >> DRAWMAN-UEFI-Logs\status.txt
    ver > DRAWMAN-UEFI-Logs\version.txt
    map -v > DRAWMAN-UEFI-Logs\map.txt
    memmap > DRAWMAN-UEFI-Logs\memmap.txt
    pci > DRAWMAN-UEFI-Logs\pci.txt
    drivers > DRAWMAN-UEFI-Logs\drivers.txt
    devices > DRAWMAN-UEFI-Logs\devices.txt
    dh > DRAWMAN-UEFI-Logs\handles.txt
    bcfg boot dump -v > DRAWMAN-UEFI-Logs\boot-options.txt
    echo COMPLETE - diagnostics written to USB EFI >> DRAWMAN-UEFI-Logs\status.txt
    echo DRAWMAN UEFI capture COMPLETE. Files saved on USB EFI.
  endif
endfor
if %dwfound% == 0 then
  echo DRAWMAN USB marker not found; no files were written.
endif
exit
