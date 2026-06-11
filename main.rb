# frozen_string_literal: true

# LifeTrack — Entry Point (Composition Root)
#
# This is the ONLY file that knows about all concrete types.
# It wires the application together by:
#   1. Creating concrete handler instances
#   2. Registering them with the EventRouter
#   3. Injecting the router into the App
#
# To add a new output:
#   1. Create a new handler file in lib/handlers/
#   2. require_relative it here
#   3. Register it with the router
# Nothing else changes — Open/Closed principle in action.

require_relative "lib/event"
require_relative "lib/handler"
require_relative "lib/event_router"
require_relative "lib/handlers/console_handler"
require_relative "lib/handlers/file_handler"
require_relative "lib/handlers/stats_handler"
require_relative "app"

# --- Composition Root ---

router = EventRouter.new

router.register(ConsoleHandler.new)
router.register(FileHandler.new)
router.register(StatsHandler.new)

App.new(router).run
