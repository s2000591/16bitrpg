return {
    start = "hello",
    nodes = {
        hello = {
            text = "WELCOME TO THE TRANSIT HUB. TELEPORTERS ARE ALONG THE WALLS. PRESS E ON A PAD TO TRAVEL. EVERY DESTINATION HAS A RETURN PAD NEXT TO YOUR ARRIVAL POINT.",
            options = {
                { text = "QUERY: CONTROLS?", next = "controls" },
                { text = "QUERY: SUGGESTED ROUTE?", next = "route" },
                { text = "ACKNOWLEDGED." },
            },
        },
        controls = { text = "MOVE: WASD. ATTACK / BREAK BUSHES AND SOFT WALLS: SPACE. USE: E. BUZZER (PLAY NOTES): M. DEBUG: F1-F6. F4 RETURNS HERE FROM ANYWHERE.", next = "hello" },
        route = { text = "VILLAGE FIRST: PEOPLE THERE HAVE TASKS. THE CRYSTAL CAVE UPGRADES YOUR BUZZER. THE PUZZLE LAB TRAINS LOGIC. DO NOT IDLE NEAR THE GARBAGE COLLECTOR.", next = "hello" },
    },
}
