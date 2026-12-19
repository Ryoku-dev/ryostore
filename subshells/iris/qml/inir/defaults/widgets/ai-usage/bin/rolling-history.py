"""Build exact rolling periods and local clock-hour chart bins."""
from bisect import bisect_right
from datetime import datetime

HOUR_MS = 3600000


def local_hour_start(epoch):
    moment = datetime.fromtimestamp(epoch).astimezone()
    start = epoch - moment.minute * 60 - moment.second
    # An offset change can begin partway through a clock hour (Lord Howe
    # advances by 30 minutes). Find the first instant with the new offset.
    offset = moment.utcoffset()
    if datetime.fromtimestamp(start).astimezone().utcoffset() == offset:
        return start
    lo, hi = start, epoch
    while lo < hi:
        mid = (lo + hi) // 2
        if datetime.fromtimestamp(mid).astimezone().utcoffset() == offset:
            hi = mid
        else:
            lo = mid + 1
    return lo


def clock_hours(messages, now, hours=48):
    if hours <= 0:
        return []
    end = int(now * 1000)
    starts = []
    hour = int(now)
    for _ in range(hours):
        start = local_hour_start(hour)
        starts.append(start * 1000)
        hour = start - 1
    starts.reverse()
    buckets = [dict(start=start, tokens=0, cacheRead=0) for start in starts]
    for message in messages:
        stamp = message["time"]
        if not starts[0] <= stamp <= end:
            continue
        bucket = buckets[bisect_right(starts, stamp) - 1]
        bucket["tokens"] += message["total"]
        bucket["cacheRead"] += message["cache_read"]
    return buckets


def rolling_period(messages, now_ms, summarize):
    end = int(now_ms)
    start = end - 24 * HOUR_MS
    buckets = [dict(start=start + index * HOUR_MS,
                    end=start + (index + 1) * HOUR_MS, tokens=0, cacheRead=0)
               for index in range(24)]
    def selected():
        for message in messages:
            stamp = message["time"]
            if not start <= stamp <= end:
                continue
            bucket = buckets[min(23, int((stamp - start) // HOUR_MS))]
            bucket["tokens"] += message["total"]
            bucket["cacheRead"] += message["cache_read"]
            yield message
    result = summarize(selected(), start)
    result.update(start=start, end=end, hours=buckets)
    return result
