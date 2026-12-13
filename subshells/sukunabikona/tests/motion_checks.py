"""Run against the native bar IPC in an isolated compositor."""
import json
import time


def run_motion_checks(ipc, screenshot):
    for style in range(5):
     ipc('workspaceMode','empty')
     ipc('state',f'{style}:rail')
     time.sleep(.6)
     for target,mode in [(True,'tiled'),(False,'empty')]:
      ipc('workspaceMode',mode)
      seen=[]
      captured=False
      for _ in range(12):
       r=json.loads(ipc('report'))
       seen.append((r['transition'],r['reveal'],r['presentedCompact']))
       if not captured and r['transition']==2 and 0.05<r['reveal']<.85:
        screenshot(f'{style}-{mode}-motion.png')
        captured=True
       if r['transition']==0: break
       time.sleep(.025)
      time.sleep(.6)
      r=json.loads(ipc('report'))
      assert r['presentedCompact']==target and r['transition']==0 and r['reveal']==1,(style,seen,r)
      assert any(phase and 0<reveal<1 for phase,reveal,_ in seen),(style,seen)
      print('Motion',style,mode,seen,flush=True)
     ipc('workspaceMode','tiled')
     ipc('workspaceMode','empty')
     time.sleep(.65)
     r=json.loads(ipc('report'))
     assert not r['presentedCompact'] and r['transition']==0,r
     ipc('workspaceMode','tiled')
     ipc('workspaceMode','fullscreen')
     r=json.loads(ipc('report'))
     assert r['fullscreen'] and r['transition']==0 and r['presentedCompact'],r
     ipc('workspaceMode','empty')
     ipc('workspaceMode','tiled')
     ipc('motion')
     r=json.loads(ipc('report'))
     assert r['presentedCompact'] and r['transition']==0,r
     ipc('workspaceMode','empty')
     ipc('motion')
     print('Motion reversal and reduced motion PASS',style,flush=True)
