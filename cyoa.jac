"""CYOA Story Game - Step 5 & 6: Scale Agnostic + AI Enhanced Gameplay"""

# Static story data (AI replaces in Step 6)
stories = {
    "start": {
        "text": "You wake in a dark forest. Paths: 1) Enter cave, 2) Climb tree, 3) Follow river.",
        "choices": {"cave": "dark_cave", "tree": "high_tree", "river": "swift_river"}
    },
    "dark_cave": {
        "text": "A goblin attacks! Choices: 1) Fight, 2) Run.",
        "choices": {"fight": "victory", "run": "escape"}
    },
    "high_tree": {
        "text": "You spot a castle. Choices: 1) Jump down, 2) Yell for help.",
        "choices": {"jump": "injury", "yell": "rescue"}
    },
    "swift_river": {
        "text": "A boat drifts by. Choices: 1) Swim to it, 2) Ignore and walk.",
        "choices": {"swim": "treasure", "walk": "lost"}
    },
    "victory": {"text": "You win! The goblin drops gold. End.", "choices": {}},
    "escape": {"text": "You flee safely. End.", "choices": {}},
    "injury": {"text": "You twist your ankle. Game over.", "choices": {}},
    "rescue": {"text": "Knights save you! End.", "choices": {}},
    "treasure": {"text": "Pirate gold! Victory!", "choices": {}},
    "lost": {"text": "Wander forever. End.", "choices": {}}
}

walker StoryWalker {
    has current_choice: str
    has player_id: str = "adventurer_" + str(rand(1000, 9999))

    can start_story
    can make_choice with scene_node entry
}

node scene_node {
    has scene_id: str
    has text: str
}

# Step 5: Scale-agnostic spawning
with entry:__main__ {
    for i in range(3):
        start_id = "start"
        root ++> scene_node(start_id, stories[start_id]["text"])
        root spawn StoryWalker()
    print("=== Step 5: Spawned 3 CYOA adventures! Each walker chooses paths independently. ===")
}

impl StoryWalker.start_story {
    start_node = root --> scene_node("start")
    if not start_node {
        start_node = root ++> scene_node("start", stories["start"]["text"])
    }
    print("Player " + self.player_id + " begins: " + start_node.text)
    visit start_node
}

# === Step 6: AI-Enhanced Gameplay with byLLM ===

ability generate_scene with byLLM {
    has prompt: str

    can run {
        result = byLLM.ask(prompt)
        return result
    }
}

impl StoryWalker.make_choice {
    if len(here.text) == 0 or not stories[here.scene_id]["choices"]:  # End scene check
        print("Player " + self.player_id + ": " + here.text)
        disengage
        return

    # Random simulated choice (replace with input() for interactive play)
    avail_choices = list(stories[here.scene_id]["choices"].keys())
    self.current_choice = avail_choices[rand(0, len(avail_choices)-1)]
    print("Player " + self.player_id + " chooses: " + self.current_choice)

    next_scene_id = stories[here.scene_id]["choices"][self.current_choice]

    # === AI-enhanced description ===
    ai_text = generate_scene(
        prompt="Describe what happens when a player chooses '" 
        + self.current_choice + 
        "' in the scene '" + here.scene_id + "'."
    )

    # Traverse: Create/find next node
    next_node = root --> scene_node(next_scene_id)
    if not next_node:
        next_node = root ++> scene_node(next_scene_id, ai_text)
    print("Player " + self.player_id + ": " + ai_text)
    visit next_node
}
