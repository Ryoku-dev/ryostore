"""Imi's declared compositor, nested inside the private capture desktop."""
import json
from pathlib import Path
import uuid

from ryostore_tools.desktop import Desktop

class ImiDesktop(Desktop):
    def start(self):
        capture_size=self.geometry
        self.geometry=None
        super().start()
        self.geometry=capture_size
        # The compositor's instance id is long; Unix sockets have a 108-byte path limit.
        self.inner_storage=self.root/"inner-run"
        self.inner_storage.mkdir(mode=0o700)
        self.inner_runtime=Path("/tmp")/("rih-"+uuid.uuid4().hex[:8])
        self.inner_runtime.symlink_to(self.inner_storage,target_is_directory=True)
        config=self.root/"hyprland.lua"
        config.write_text('hl.monitor({output="",mode="preferred",position="auto",scale=1})\nhl.config({general={border_size=0},misc={disable_hyprland_logo=true,disable_splash_rendering=true,disable_watchdog_warning=true,force_default_wallpaper=0},animations={enabled=false}})\n')
        env=dict(self.env,XDG_RUNTIME_DIR=str(self.inner_runtime),WAYLAND_DISPLAY=str(self.runtime/self.env["WAYLAND_DISPLAY"]),AQ_DRM_DEVICES="/dev/ryoku-test-no-drm",HYPRLAND_NO_SD_NOTIFY="1",XDG_CURRENT_DESKTOP="Hyprland",XDG_SESSION_DESKTOP="Hyprland")
        self.inner=self.shell_process(["Hyprland","-c",str(config)],self.root/"hyprland.log",env=env)
        def socket():return list(self.inner_runtime.glob("hypr/*/.socket.sock"))
        ipc=self.wait(socket,self.inner,"Private Hyprland IPC did not start; see "+str(self.root),seconds=30)[0]
        env["HYPRLAND_INSTANCE_SIGNATURE"]=ipc.parent.name
        def monitors():
            result=self.run(["hyprctl","-j","monitors"],env=env,check=False)
            if result.returncode:return False
            return json.loads(result.stdout) or False
        self.wait(monitors,self.inner,"Private Hyprland has no output; see "+str(self.root))
        def parent_window():
            rows=json.loads(self.run(["niri","msg","-j","windows"]).stdout)
            return next((row for row in rows if row["pid"]==self.inner.pid),None)
        window=self.wait(parent_window,self.inner,"Nested compositor's parent window is missing")
        self.run(["niri","msg","action","fullscreen-window","--id",str(window["id"])])
        if capture_size:
            parent_output=monitors()[0]["name"]
            self.run(["hyprctl","output","create","headless","imi-capture"],env=env)
            width,height=capture_size
            self.run(["hyprctl","eval",f'hl.monitor({{output="imi-capture",mode="{width}x{height}@60",position="0x0",scale=1}})'],env=env)
            self.run(["hyprctl","eval",'hl.monitor({output="'+parent_output+'",disabled=true})'],env=env)
            self.wait(lambda:(rows:=monitors()) and len(rows)==1 and [rows[0]["width"],rows[0]["height"]]==list(capture_size),self.inner,"Private capture output did not reach the requested resolution")
        env["WAYLAND_DISPLAY"]=next(p.name for p in self.inner_runtime.glob("wayland-*") if not p.name.endswith(".lock"))
        self.output_name=monitors()[0]["name"]
        self.env=env
        return self

    def layers(self):
        monitors=json.loads(self.run(["hyprctl","-j","layers"]).stdout)
        return [dict(row,output=name,layer=["Background","Bottom","Top","Overlay"][int(level)])
            for name,monitor in monitors.items() for level,rows in monitor["levels"].items() for row in rows]

    def screenshot(self,path,region=None):
        self.run(["grim",*(["-g",region] if region else ["-o",self.output_name]),str(path)])

    def close(self):
        super().close()
        if hasattr(self,"inner_runtime"):self.inner_runtime.unlink(missing_ok=True)
