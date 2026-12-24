import QtQuick

QtObject {
    id: root

    property string username: ""
    property bool loading: false
    property string errorMessage: ""

    property int totalSolved: 0
    property int easySolved: 0
    property int mediumSolved: 0
    property int hardSolved: 0

    signal statsUpdated()

    function fetchStats() {
        if (username.trim() === "") {
            errorMessage = "Enter a LeetCode username."
            return
        }

        loading = true
        errorMessage = ""

        const xhr = new XMLHttpRequest()

        xhr.open("POST", "https://leetcode.com/graphql")

        xhr.setRequestHeader(
            "Content-Type",
            "application/json"
        )

        const query = `
            query userProblemsSolved($username: String!) {
                matchedUser(username: $username) {
                    submitStats {
                        acSubmissionNum {
                            difficulty
                            count
                        }
                    }
                }
            }
        `

        const payload = {
            query: query,
            variables: {
                username: username.trim()
            }
        }

        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return

            root.loading = false

            if (xhr.status !== 200) {
                root.errorMessage = "Unable to connect to LeetCode."
                return
            }

            try {
                const response = JSON.parse(xhr.responseText)

                if (response.errors || !response.data ||
                    !response.data.matchedUser) {
                    root.errorMessage = "User not found or API error."
                    return
                }

                const stats = response.data.matchedUser
                    .submitStats.acSubmissionNum

                let total = 0
                let easy = 0
                let medium = 0
                let hard = 0

                for (let i = 0; i < stats.length; i++) {
                    const item = stats[i]

                    if (item.difficulty === "All")
                        total = item.count
                    else if (item.difficulty === "Easy")
                        easy = item.count
                    else if (item.difficulty === "Medium")
                        medium = item.count
                    else if (item.difficulty === "Hard")
                        hard = item.count
                }

                root.totalSolved = total
                root.easySolved = easy
                root.mediumSolved = medium
                root.hardSolved = hard

                root.statsUpdated()
            } catch (e) {
                root.errorMessage = "Invalid response from LeetCode."
            }
        }

        xhr.onerror = function() {
            root.loading = false
            root.errorMessage = "Network request failed."
        }

        xhr.send(JSON.stringify(payload))
    }
}