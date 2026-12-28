// Clockwise inner opening. Drawing and the Wayland region use the same vertices.
// Each edge uses local (along, inward) coordinates; no orientation-specific paths.
function opening(w, h, bands, radius, joinRadius, capRadius, bodies, smoothing) {
    if (w <= 0 || h <= 0) return []
    const lengths = [w, h, w, h]
    const cross = [h, w, h, w]
    const edges = ["top", "right", "bottom", "left"]
    const ease = reach(smoothing, 0.84), lean = 1.3
    const lanes = edges.map((edge, i) => {
        const base = Math.max(0, bands[i])
        const spans = bodies.filter(b => b.edge === edge && b.depth > base + 0.01 && b.span > 0)
            .map(b => ({
                lo: Math.max(0, b.center - b.span / 2),
                hi: Math.min(lengths[i], b.center + b.span / 2),
                depth: Math.min(cross[i] - bands[(i+2)%4], b.depth),
                corner: b.corner ?? false
            })).sort((a,b) => a.lo-b.lo)
        const merged = []
        for (const s of spans) {
            const last = merged[merged.length-1]
            if (last && s.lo - last.hi < 2 * joinRadius) {
                last.hi = Math.max(last.hi, s.hi)
                last.depth = Math.max(last.depth, s.depth)
                last.corner = last.corner || s.corner
            } else merged.push(s)
        }
        return merged
    })
    function joined(i, spans) {
        const first = spans[0], last = spans[spans.length-1]
        return { start: first?.corner && first.lo <= bands[(i+3)%4] + radius + joinRadius ? first : null,
            end: last?.corner && last.hi >= lengths[i] - bands[(i+1)%4] - radius - joinRadius ? last : null }
    }
    const ends = lanes.map((spans, i) => joined(i, spans))
    const profiles = lanes.map((spans, i) => {
        const base = Math.max(0, bands[i]), n = ends[(i+1)%4].start, p = ends[(i+3)%4].end, k = (i+3)%4
        const shown = spans.filter(s => !(n && s.lo >= lengths[i] - n.depth && s.depth < n.hi)
            && !(p && s.hi <= p.depth && s.depth <= lengths[k] - p.lo))
        for (const s of shown) s.bend = shoulder(s.depth - base, joinRadius, capRadius, smoothing, Infinity, Infinity)
        const own = joined(i, shown)
        return { base, spans: shown, start: own.start ? own.start.depth : base, end: own.end ? own.end.depth : base,
            startJoined: !!own.start, endJoined: !!own.end }
    })
    const points = []
    // A segment lying on the surface's own border (a zero-depth band) is no drawn edge: the rim skips it.
    points.border = []
    let lastEdge = -1, lastDepth = -1
    function point(i, t, d) {
        return i === 0 ? [t,d] : i === 1 ? [w-d,t] : i === 2 ? [w-t,h-d] : [d,h-t]
    }
    function push(p, border) {
        const last = points[points.length-1]
        if (last && Math.abs(last[0]-p[0])<0.001 && Math.abs(last[1]-p[1])<0.001) return
        points.push(p)
        points.border.push(border)
    }
    function line(i,t,d) {
        push(point(i,t,d), d<=0 && lastEdge===i && lastDepth<=0)
        lastEdge = i; lastDepth = d
    }
    // The bend at the corner point (ct, cd), turning by `turn`, with the radius r. Each end reaches as far along its own
    // straight as it was given: the circle's own tangent, or further, easing into the same curve.
    function arc(i,ct,cd,t,d,r,turn) {
        const a = points[points.length-1], c = point(i,ct,cd), b = point(i,t,d), tangent = r*Math.tan(turn/2)
        const ea = Math.hypot(a[0]-c[0],a[1]-c[1]), eb = Math.hypot(b[0]-c[0],b[1]-c[1])
        const n = Math.max(1, Math.ceil(Math.sqrt(Math.max(ea,eb))*3)), ka = handle(ea,tangent,turn), kb = handle(eb,tangent,turn)
        const p = [a[0]+(c[0]-a[0])*ka, a[1]+(c[1]-a[1])*ka], q = [b[0]+(c[0]-b[0])*kb, b[1]+(c[1]-b[1])*kb]
        for (let j=1;j<=n;j++) {
            const u=j/n, v=1-u, w0=v*v*v, w1=3*v*v*u, w2=3*v*u*u, w3=u*u*u
            push([w0*a[0]+w1*p[0]+w2*q[0]+w3*b[0], w0*a[1]+w1*p[1]+w2*q[1]+w3*b[1]], false)
        }
        lastEdge = i; lastDepth = d
    }
    // A body in the corner shares its length between the frame's corner and its own cap, each in its own proportion.
    function shared(r, s, room) {
        return r + s.bend.capReach <= room ? r : Math.max(0, room) * r / Math.max(0.001, r + s.bend.capReach)
    }
    const corners = profiles.map((p,i) => {
        const prev = profiles[(i+3)%4], next = profiles[(i+1)%4], k = (i+3)%4
        let r = Math.max(0, Math.min(radius, (lengths[i]-prev.end-next.start)/2,
            (cross[i]-p.start-profiles[(i+2)%4].end)/2))
        if (p.startJoined) r = shared(r, p.spans[0], p.spans[0].hi-prev.end)
        if (prev.endJoined) r = shared(r, prev.spans[prev.spans.length-1], lengths[k]-p.start-prev.spans[prev.spans.length-1].lo)
        return r
    })
    // How far a corner reaches along an edge: it eases only into the straight that is free before the first body.
    function cornerRoom(i, atEnd) {
        const p = profiles[i], a = profiles[(i+3)%4].end, b = lengths[i]-profiles[(i+1)%4].start
        const r = corners[atEnd ? (i+1)%4 : i], s = p.spans[atEnd ? p.spans.length-1 : 0]
        const joined = atEnd ? p.endJoined : p.startJoined
        const room = !s ? (b-a)/2 : joined ? (atEnd ? b-s.lo : s.hi-a)-s.bend.capReach : (atEnd ? b-s.hi : s.lo-a)-s.bend.out
        return Math.max(r, Math.min(r*ease, room))
    }
    function cornerReach(i, atEnd) {
        const own = cornerRoom(i, atEnd), other = atEnd ? cornerRoom((i+1)%4, false) : cornerRoom((i+3)%4, true)
        return Math.min(own, other*lean)
    }
    for (let i=0;i<4;i++) {
        const p=profiles[i], prev=profiles[(i+3)%4], next=profiles[(i+1)%4]
        const start=prev.end+cornerReach(i,false), end=lengths[i]-next.start-cornerReach(i,true)
        line(i,start,p.start)
        let cursor=start
        for (let j=0;j<p.spans.length;j++) {
            const s=p.spans[j]
            const lo=Math.max(cursor, Math.min(end,s.lo))
            const hi=Math.max(lo,Math.min(end,s.hi))
            const joinsStart=j===0 && p.startJoined
            const joinsEnd=j===p.spans.length-1 && p.endJoined
            const depth=Math.max(p.base,s.depth), bump=depth-p.base
            const before=Math.max(0,lo-cursor), after=Math.max(0,j<p.spans.length-1 ? (p.spans[j+1].lo-hi)/2 : end-hi)
            const inside=joinsStart || joinsEnd ? hi-lo : (hi-lo)/2
            if (!joinsStart) {
                const s0=shoulder(bump,joinRadius,capRadius,smoothing,before,inside)
                line(i,lo-s0.out,p.base)
                arc(i,lo-s0.run,p.base,lo-s0.run+s0.joinReach*s0.cos,p.base+s0.joinReach*s0.sin,s0.join,s0.turn)
                line(i,lo-s0.capReach*s0.cos,depth-s0.capReach*s0.sin)
                arc(i,lo,depth,lo+s0.capReach,depth,s0.cap,s0.turn)
            }
            if (joinsEnd) { line(i,end,depth); cursor=end; break }
            const s1=shoulder(bump,joinRadius,capRadius,smoothing,after,inside)
            line(i,Math.max(cursor,hi-s1.capReach),depth)
            arc(i,hi,depth,hi+s1.capReach*s1.cos,depth-s1.capReach*s1.sin,s1.cap,s1.turn)
            line(i,hi+s1.run-s1.joinReach*s1.cos,p.base+s1.joinReach*s1.sin)
            arc(i,hi+s1.run,p.base,hi+s1.out,p.base,s1.join,s1.turn)
            cursor=hi+s1.out
        }
        line(i,end,p.end)
        const corner=corners[(i+1)%4]
        arc(i,lengths[i]-next.start,p.end,lengths[i]-next.start,p.end+cornerReach((i+1)%4,false),corner,Math.PI/2)
        lastEdge = -1
    }
    return points
}

// How far past its radius a bend reaches along its straight, from 1 (a circular arc). At 1.84, the frame's own corners,
// it is continuous: no jump in curvature where it leaves the straight (a squircle's reach).
function reach(smoothing, most) {
    return 1 + most * Math.max(0, Math.min(100, Number(smoothing) || 0)) / 100
}

// The cubic's handle, as a share of `extent`: the middle of the bend stands where the circle's does.
function handle(extent, tangent, turn) {
    const longer = tangent > 0 ? Math.max(1, extent / tangent) : 1
    return 4 / 3 * (1 - 1 / (longer * (1 + Math.cos(turn / 2))))
}

// How far an S may lean: past this its wall reads as a ramp, and the bends give up radius instead.
var steepest = 68 * Math.PI / 180

// A body's end, as an S from the edge it stands on to its own top: the join, a straight wall, the cap. A bump too low for
// both bends to turn a full quarter leans the wall out, so they keep their radius and the S stays one line. Easing here is
// slight: two bends this close are one curve already. `room` is the free edge beside the body, `inside` the body's own
// length for this cap: short of them, all shrinks alike.
function shoulder(bump, join, cap, smoothing, room, inside) {
    const ease = reach(smoothing, 0.3), most = Math.max(0, bump) / (1 - Math.cos(steepest))
    const fit = Math.min(1, most / Math.max(0.001, ease * (join + cap)))
    function at(scale) {
        const j = join * fit * scale, c = cap * fit * scale, whole = ease * (j + c)
        const turn = whole > 0 && bump < whole ? Math.acos(1 - Math.max(0, bump) / whole) : Math.PI / 2
        const tangent = ease * Math.tan(turn / 2), run = turn < Math.PI / 2 - 1e-6 ? bump / Math.tan(turn) : 0
        return { join: j, cap: c, turn, run, cos: Math.cos(turn), sin: Math.sin(turn),
            joinReach: j * tangent, capReach: c * tangent, out: run + j * tangent }
    }
    let best = at(1)
    if (best.out <= room && best.capReach <= inside) return best
    let lo = 0, hi = 1
    for (let i = 0; i < 14; i++) {
        const mid = (lo + hi) / 2, next = at(mid)
        if (next.out <= room && next.capReach <= inside) lo = mid
        else hi = mid
    }
    return at(lo)
}

// How far a body's bend runs along its edge past the body.
function flare(bump, join, cap, smoothing) {
    return shoulder(bump, join, cap, smoothing, Infinity, Infinity).out
}

// How far from a body's end a plate stands so it keeps the same breath to the cap as to the straight edge beside it.
function contentInset(bump, join, cap, smoothing, plateInset, plateRadius) {
    const s = shoulder(bump, join, cap, smoothing, Infinity, Infinity), tan = Math.tan(s.turn / 2)
    return Math.max(plateInset, (plateInset + plateRadius) * tan - plateRadius,
        s.cap > plateInset + plateRadius ? s.cap * tan - plateRadius : 0)
}

// The drawn edges as open runs: each stretch between two segments on the surface's border.
function strokes(points) {
    const count = points.length
    if (count < 2) return []
    const first = points.border.indexOf(true, 1)
    if (first < 0) return [points.concat([points[0]])]
    const out = []
    let run = [points[first]]
    for (let j=1;j<=count;j++) {
        const at=(first+j)%count
        const a=points[(at+count-1)%count], b=points[at]
        // The closing segment joins the last edge's end to the first edge's start: the same corner.
        const border = at===0 ? (a[0]===b[0] || a[1]===b[1]) && points.border[count-1] : points.border[at]
        if (border) {
            if (run.length>1) out.push(run)
            run=[b]
        } else run.push(b)
    }
    if (run.length>1) out.push(run)
    return out
}

function polyline(points) {
    return "M"+points.map(p=>p[0].toFixed(3)+" "+p[1].toFixed(3)).join(" L")
}

// With a band all round the surface is the screen less its opening; a body alone is its own edge, closed along the border.
function path(w,h,points,banded) {
    if (!points.length) return ""
    if (!banded) return strokes(points).map(s=>polyline(s)+" Z").join(" ")
    return "M0 0 H"+w+" V"+h+" H0 Z "+polyline(points)+" Z"
}

function strokePath(points) {
    return strokes(points).map(polyline).join(" ")
}

// Scan-convert the hole, not the full screen. Consecutive identical spans
// are one region; the compositor never blurs the transparent opening.
function runs(w,h,points,ox,oy,clipW,clipH) {
    if (!points.length || w<=0 || h<=0) return []
    const inset = 0.5
    const ymin=Math.max(0,Math.ceil(oy+inset-0.5)), ymax=Math.min(clipH,Math.ceil(oy+h-inset-0.5))
    const xmin=Math.max(0,Math.ceil(ox+inset-0.5)), xmax=Math.min(clipW,Math.ceil(ox+w-inset-0.5))
    if (xmax<=xmin || ymax<=ymin) return []
    const count=ymax-ymin, n=points.length
    const changed=new Uint8Array(count+1)
    changed[0]=1
    function mark(from, to) {
        for (let y=Math.max(0,from-ymin);y<=Math.min(count-1,to-ymin);y++) changed[y]=1
    }
    for (let j=0;j<n;j++) {
        const a=points[j], b=points[j+1<n ? j+1 : 0]
        if (a[1]===b[1]) continue
        const top=Math.min(a[1],b[1])+oy, bottom=Math.max(a[1],b[1])+oy
        if (a[0]!==b[0]) mark(Math.ceil(top-1),Math.ceil(bottom))
        else { mark(Math.ceil(top-1),Math.ceil(top)); mark(Math.ceil(bottom-1),Math.ceil(bottom)) }
    }
    const rows=[], at=new Int32Array(count+1)
    // The terminal row must be installed before propagating backwards.
    // A contour clipped at the bottom may have no later marked row; leaving
    // the default zero there sends the intersection loop back to the top.
    at[count]=count
    for (let y=count-1;y>=0;y--) at[y]=changed[y] ? y : at[y+1]
    const slot=new Int32Array(count).fill(-1)
    for (let y=0;y<count;y++) if (changed[y]) { slot[y]=rows.length; rows.push(y) }
    const holes=rows.map(() => []), xs=rows.map(() => [])
    for (let pass=0;pass<3;pass++) {
        const dy=(pass-1)*inset
        if (pass>0) for (const row of xs) row.length=0
        for (let j=0;j<n;j++) {
            const a=points[j], b=points[j+1<n ? j+1 : 0], ay=a[1], by=b[1]
            if (ay===by) continue
            const ax=a[0], run=b[0]-ax, rise=by-ay
            const lo=Math.max(ymin,Math.ceil(Math.min(ay,by)+oy-0.5-dy))
            const hi=Math.min(ymax,Math.ceil(Math.max(ay,by)+oy-0.5-dy))
            for (let y=lo<hi ? at[lo-ymin] : count;y<hi-ymin;y=at[y+1])
                xs[slot[y]].push(ox+ax+run*(y+ymin+0.5+dy-oy-ay)/rise)
        }
        for (let i=0;i<rows.length;i++) {
            const row=xs[i], hole=holes[i]
            for (let k=1;k<row.length;k++) {
                const v=row[k]
                let m=k-1
                while (m>=0 && row[m]>v) { row[m+1]=row[m]; m-- }
                row[m+1]=v
            }
            for (let k=0;k+1<row.length;k+=2) {
                const a=Math.max(xmin,Math.min(xmax,Math.floor(row[k]-inset-0.5)+1))
                const b=Math.max(xmin,Math.min(xmax,Math.ceil(row[k+1]+inset-0.5)))
                if (b>a) hole.push(a,b)
            }
        }
    }
    const out=[]
    let spans=[], rects=[]
    for (let y=0;y<count;y++) {
        if (!changed[y]) {
            for (const r of rects) r.height++
            continue
        }
        const hole=holes[slot[y]]
        for (let i=2;i<hole.length;i+=2) {
            const a=hole[i], b=hole[i+1]
            let k=i-2
            while (k>=0 && hole[k]>a) { hole[k+2]=hole[k]; hole[k+3]=hole[k+1]; k-=2 }
            hole[k+2]=a; hole[k+3]=b
        }
        const now=[], kept=[]
        let cursor=xmin
        for (let i=0;i<hole.length;i+=2) {
            if (hole[i]>cursor) now.push(cursor,hole[i])
            cursor=Math.max(cursor,hole[i+1])
        }
        if (cursor<xmax) now.push(cursor,xmax)
        let p=0
        for (let i=0;i<now.length;i+=2) {
            while (p<spans.length && (spans[p]<now[i] || (spans[p]===now[i] && spans[p+1]<now[i+1]))) p+=2
            let r=p<spans.length && spans[p]===now[i] && spans[p+1]===now[i+1] ? rects[p/2] : null
            if (!r) { r={x:now[i],y:y+ymin,width:now[i+1]-now[i],height:0}; out.push(r) }
            r.height++
            kept.push(r)
        }
        spans=now; rects=kept
    }
    return out
}
