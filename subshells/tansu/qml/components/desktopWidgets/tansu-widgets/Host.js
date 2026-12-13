.pragma library
// Shared by every Tansu widget face in one shell: which lyrics face hosts the lyrics
// source picker, so one picker window exists however many lyrics faces (monitors) there are.

var lyricsHost = null

function claimLyrics(who) {
    if (lyricsHost === null || lyricsHost === who) {
        lyricsHost = who
        return true
    }
    return false
}

function releaseLyrics(who) {
    if (lyricsHost === who)
        lyricsHost = null
}
