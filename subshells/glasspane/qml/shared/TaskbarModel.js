function layout(width,left,right,base,search,view,apps,centered) {
    const gap=4
    const minX=left+8
    const maxX=width-right-8
    const space=Math.max(0,maxX-minX)
    const searchWidth=search ? Math.min(188,Math.max(44,space-base-(view?base+gap:0)-gap-(apps?base+gap:0))) : 0
    const fixed=base+(search?searchWidth+gap:0)+(view?base+gap:0)
    const appWidth=Math.max(0,Math.min(apps,space-fixed-(apps?gap:0)))
    const total=fixed+(appWidth?appWidth+gap:0)
    return {searchWidth,appWidth,x:centered?Math.max(minX,Math.min((width-total)/2,maxX-total)):minX,total}
}
function reorder(pins,id,delta) {
    const next=Array.from(pins)
    const i=next.indexOf(id)
    if(i<0 || !Number.isFinite(delta)) return next
    const j=Math.max(0,Math.min(next.length-1,i+Math.round(delta)))
    if(i!==j) next.splice(j,0,next.splice(i,1)[0])
    return next
}
function workspaceWindows(windows,id,output) {
    return windows.filter(w=>String(w.workspace)===String(id) && (!w.output || w.output===output))
}
function frame(height,floating) {
    const barHeight=Math.max(40,Math.min(64,height))
    const margin=floating ? 8 : 0
    const clearance=floating ? 8 : 0
    return {height:barHeight,margin,clearance,zone:barHeight+margin+clearance,radius:margin}
}
if(typeof module!=="undefined") module.exports={layout,reorder,workspaceWindows,frame}
