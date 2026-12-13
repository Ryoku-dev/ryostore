pragma ComponentBehavior: Bound

import QtQuick
import "../../../.."
import "../../../../shared/common"
import "../../../../shared/services"

/** Speech is being transcribed. */
ContinuousSource {
    id: source

    activityId: "dictation"
    condition: DictationService.busy && (Config.options?.dictation?.showInIsland ?? true)
}
