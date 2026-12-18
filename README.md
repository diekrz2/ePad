# ePad
A simple text editor written in Elementary and Python. Recently made compatible with Bodhi Linux 7.

This repo is a fork of: https://github.com/JeffHoogland/ePad


![alt text](http://i.imgur.com/Hrtqkgl.png "ePad")

## Requirements for Bodhi Linux 7:
***python3:***
```
sudo apt install python3-full
```
***gettext:***
```
sudo apt install gettext
```
***python3-efl:***
```
sudo apt install python3-efl
```

## Changelog 0.9.6 -> 1.0.0

- Bugs related to text search and string replacement have been fixed. These functions now handle characters such as `€`, `&`, `>`, and `<` without issues.
- A `/data` folder has been added containing a new icon and the .desktop.in file.
- The dependency on `python-elm-extensions` (not present in the Bodhi Linux repositories) has been removed by including the required libraries in an `/epad_ext` folder along with the original BSD license. As a result, the app now only depends on python3-efl, which is available in the Bodhi Linux 7 repositories.
Source: https://github.com/BodhiDev/python3-elm-extensions
- The project has been localized: a translatable .pot file has been generated in the `/po` folder, together with an initial Italian translation.
- The man page (epad.1) has been updated by removing some obsolete information that had remained from 2014.

### To-do: 
Fix 'Save' and 'Save as'.

## Installation:
```
meson setup build
ninja -C build
sudo ninja -C build install
```

**Credits:**
- [Jeff Hoogland](http://www.jeffhoogland.com/)
- [Robert Wiley](https://github.com/rbtylee)
- [Kai Huuhko](https://github.com/kaihu)
- [Scimmia22](https://github.com/Scimmia22) 
  
*Bodhi Linux 7 compatibility, icon, minor bug fixes, localization
and meson build:*
- [diekrz2](https://github.com/diekrz2)

