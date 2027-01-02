import QtQuick
import QtTest
import "../qml/drawers/calendar.js" as Cal

TestCase {
    name: "Calendar"

    function test_a_day_step_crosses_months_and_years() {
        compare(Cal.addDays("2026-12-31", 1), "2027-01-01");
        compare(Cal.addDays("2028-03-01", -1), "2028-02-29");
    }
    function test_a_day_step_survives_clock_changes() {
        // European summer time starts 2026-03-29, US 2026-03-08
        compare(Cal.addDays("2026-03-28", 7), "2026-04-04");
        compare(Cal.addDays("2026-03-07", 2), "2026-03-09");
    }
    function test_a_month_step_keeps_the_day_or_takes_the_last_one() {
        compare(Cal.addMonths("2026-12-23", 1), "2027-01-23");
        compare(Cal.addMonths("2026-01-31", 1), "2026-02-28");
        compare(Cal.addMonths("2026-01-15", -1), "2025-12-15");
    }
    function test_the_month_is_always_six_weeks() {
        // 1 December 2026 is a Tuesday
        const sunday = Cal.month("2026-12-23", 0), monday = Cal.month("2026-12-23", 1);
        compare(sunday.length, 42);
        compare(sunday[0].key, "2026-11-29");
        compare(monday[0].key, "2026-11-30");
        compare(monday[1].key, "2026-12-01");
        compare(monday[41].key, "2027-01-10");
        verify(!monday[0].inMonth);
        verify(monday[1].inMonth);
        // 1 February 2027 is a Monday
        compare(Cal.month("2027-02-10", 1)[0].key, "2027-02-01");
    }
    function test_a_typed_line_gives_an_optional_time() {
        compare(Cal.parseEntry("9:30 dentist"), { time: "09:30", endTime: "", text: "dentist" });
        compare(Cal.parseEntry("14:00-15:30 review"), { time: "14:00", endTime: "15:30", text: "review" });
        compare(Cal.parseEntry("22:00-01:30 party"), { time: "22:00", endTime: "01:30", text: "party" });     // past midnight
        compare(Cal.parseEntry("  mum's birthday "), { time: "", endTime: "", text: "mum's birthday" });
        compare(Cal.parseEntry("25:00 odd"), { time: "", endTime: "", text: "25:00 odd" });
        compare(Cal.parseEntry("14:00"), { time: "", endTime: "", text: "14:00" });
    }
}
