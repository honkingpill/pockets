#!/usr/bin/env python3
from pathlib import Path
import json,shutil,sys,os,time
src=Path(__file__).resolve().parent
cfg=Path.home()/'.config'
dest=cfg/'pockets'
plugin=cfg/'omarchy/plugins/art.pockets'
mark='# Pockets v1'
def edit(path,block,remove=False):
    text=path.read_text()
    if remove and block not in text: raise SystemExit('Binding changed, remove manually: '+str(path))
    if not remove and ('Pockets v1' in text or 'art.pockets/pockets.lua' in text): raise SystemExit('Already configured')
    shutil.copy2(path,str(path)+'.bak-pockets-'+str(time.time_ns()))
    path.write_text(text.replace(block,'',1) if remove else text+block)
def install(mode,path):
    if dest.exists() or plugin.exists(): raise SystemExit('Existing Pockets installation, nothing overwritten')
    if not path.is_file(): raise SystemExit('Config missing: '+str(path))
    if mode!='omarchy':
        import gi
        gi.require_version('Gtk4LayerShell','1.0')
        gi.require_version('Gtk','4.0')
        from gi.repository import Gtk4LayerShell,Gtk
    if 'Pockets v1' in path.read_text() or 'art.pockets/pockets.lua' in path.read_text(): raise SystemExit('Already configured')
    dest.mkdir(parents=True)
    shutil.copytree(src/'art.pockets',dest/'art.pockets')
    shutil.copytree(src/'qs',dest/'qs')
    for f in ('pockets','setup.py','README.md','waybar.json'): shutil.copy2(src/f,dest/f)
    def first(*cmds): return next((c for c in cmds if shutil.which(c.split()[0])),None)
    apps={'a':first('Telegram','telegram-desktop','telegram'),'d':first('omarchy-launch-terminal --app-id=art.pockets.term','xdg-terminal-exec','foot','kitty','alacritty','ghostty','wezterm start','xterm'),'f':first('obsidian')}
    for k,v in apps.items():
        if not v: print('Missing app for',k,'— see README.md')
    (dest/'apps.json').write_text(json.dumps(apps,indent=2))
    (dest/'mode').write_text(mode)
    if mode=='legacy':
        block='\n# Pockets v1\nunbind = SUPER, S\nbind = SUPER, S, exec, ~/.config/pockets/pockets\n'
    else:
        lua=(src/'art.pockets/pockets.lua').read_text().splitlines()
        lua[1]='local apps = {'+', '.join(k+'='+json.dumps(v) for k,v in apps.items() if v)+'}'
        if mode=='omarchy':
            plugin.parent.mkdir(parents=True,exist_ok=True)
            shutil.copytree(src/'art.pockets',plugin)
            file=plugin/'pockets.lua'
        else:
            file=dest/'pockets.lua'
            lua=[line.replace('o.rebind("SUPER + S", "Pockets", function()', 'hl.unbind("SUPER + S")\nhl.bind("SUPER + S", function()').replace('omarchy-shell shell toggle art.pockets','~/.config/pockets/pockets') for line in lua]
        file.write_text('\n'.join(lua)+'\n')
        block='\n-- Pockets v1\ndofile(os.getenv("HOME") .. "/'+str(file.relative_to(Path.home()))+'")\n'
    (dest/'install.json').write_text(json.dumps([str(path),block,mode]))
    edit(path,block)
    print('Installed. Reload Hyprland with hyprctl reload')
    if mode=='omarchy': print('omarchy plugin enable art.pockets --after omarchy.workspaces')
def remove():
    path,block,mode=json.loads((dest/'install.json').read_text())
    edit(Path(path),block,True)
    stamp='.disabled-'+str(time.time_ns())
    if mode=='omarchy' and plugin.exists(): plugin.rename(cfg/('art.pockets'+stamp))
    dest.rename(cfg/('pockets'+stamp))
    print('Removed binding, files archived. Reload Hyprland.')
if __name__=='__main__':
    modes={'omarchy':'bindings.lua','lua':'hyprland.lua','legacy':'hyprland.conf'}
    arg=sys.argv[1] if len(sys.argv)>1 else ''
    if arg=='remove': remove()
    elif arg in modes: install(arg,Path(sys.argv[2]).expanduser().resolve() if len(sys.argv)>2 else cfg/'hypr'/modes[arg])
    else: raise SystemExit('python3 setup.py omarchy|lua|legacy [config] | remove')
