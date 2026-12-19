project('epad', version: '1.0.0',
  license: 'GPL-3.0-or-later',
  meson_version: '>= 0.61.0')

# Where translators and users report problems (goes in the .pot header)
bugs_url = 'https://github.com/diekrz2/ePad/issues'

i18n = import('i18n')

datadir    = get_option('datadir')
pkgdatadir = datadir / 'epad'
localedir  = get_option('localedir')

# --- program: script + private modules in share/epad, bin/epad is a symlink ---
install_data('src/epad', install_dir: pkgdatadir, install_mode: 'rwxr-xr-x')
install_subdir('src/epad_ext', install_dir: pkgdatadir,
  exclude_directories: ['__pycache__'])
install_symlink('epad', install_dir: get_option('bindir'),
  pointing_to: '..' / datadir / 'epad' / 'epad')

# --- man page, icon ---
install_man('man/epad.1')
install_data('data/icons/epad.png',
  install_dir: datadir / 'icons' / 'hicolor' / '256x256' / 'apps')

# --- translated .desktop (msgfmt --desktop) ---
desktop = i18n.merge_file(
  input: 'data/epad.desktop.in',
  output: 'epad.desktop',
  type: 'desktop',
  po_dir: 'po',
  install: true,
  install_dir: datadir / 'applications')

# --- translations: po/<lang>.po -> <localedir>/<lang>/LC_MESSAGES/epad.mo ---
# (po/LINGUAS lists the languages). Do NOT use the generated epad-pot/epad-update-po
# targets: xgettext cannot parse the Python script and the .desktop file in one run.
# Use the "pot" and "update-po" targets below instead.
subdir('po')

# --- licence files (packages can pass -Dinstall_docs=false) ---
if get_option('install_docs')
  install_data('COPYING', 'README.md', install_dir: datadir / 'doc' / 'epad')
endif

# --- maintenance targets (keep using xgettext per language: see README) ---
sh = find_program('sh')
xgettext_opts = '--from-code=UTF-8 --package-name=ePad --package-version=@0@ --msgid-bugs-address=@1@'.format(
  meson.project_version(), bugs_url)
# Both calls need the header options: the second one (-j) rewrites the header.
run_target('pot', command: [sh, '-c',
  'cd "$MESON_SOURCE_ROOT" && ' +
  'xgettext --language=Python --keyword=_ ' + xgettext_opts + ' -o po/epad.pot src/epad && ' +
  'xgettext ' + xgettext_opts + ' -j -o po/epad.pot data/epad.desktop.in'])
run_target('update-po', command: [sh, '-c',
  'cd "$MESON_SOURCE_ROOT" && for l in $(grep -hv "^#" po/LINGUAS); do ' +
  'msgmerge --update --backup=none po/$l.po po/epad.pot || exit 1; done'])

# --- tests: meson test -C build ---
test('python syntax', find_program('python3'),
  args: ['-c', 'import ast, sys; ast.parse(open(sys.argv[1], encoding="utf-8").read())',
         files('src/epad')])
test('version matches', find_program('grep'),
  args: ['-q', '^__version__ = "@0@"'.format(meson.project_version()), files('src/epad')])
dfv = find_program('desktop-file-validate', required: false)
if dfv.found()
  test('desktop file', dfv, args: [desktop])
endif
