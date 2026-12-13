function canonical(value) {
    return String(value || "").trim().replace(/\.desktop$/i,"").toLowerCase()
}

function unique(values) {
    const result=[]
    const seen=new Set()
    for (const value of values) {
        const key=canonical(value)
        if (key && !seen.has(key)) { seen.add(key); result.push(value) }
    }
    return result
}

function starter(apps, groups) {
    const result=[]
    for (const group of groups) {
        for (const name of group) {
            const app=apps.find(a=>canonical(a.id)===canonical(name))
            if (app) { result.push(app.id); break }
        }
    }
    return unique(result)
}

function search(apps, query) {
    const term=String(query || "").trim().toLowerCase()
    if (!term) return apps
    const score=a=>a.name.toLowerCase()===term ? 0 : a.name.toLowerCase().startsWith(term) ? 1 : 2
    return apps.filter(a=>(a.name+" "+a.id+" "+(a.genericName || "")).toLowerCase().includes(term))
        .sort((a,b)=>score(a)-score(b) || a.name.localeCompare(b.name))
}

function recent(ids,id) {
    return unique([id].concat(ids)).slice(0,24)
}

if (typeof module !== "undefined") module.exports={canonical,unique,starter,search,recent}
