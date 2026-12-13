function locationFor(settings, legacyCity, complete) {
    if (complete || (settings && Object.prototype.hasOwnProperty.call(settings, "weatherLocation")))
        return null;
    const city = String(legacyCity || "").trim();
    return city.length ? city : null;
}
