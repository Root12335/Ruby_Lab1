# frozen_string_literal: true

require_relative "lib/event"

# The CLI menu loop for LifeTrack.
#
# App is responsible for user interaction only: displaying the menu,
# reading input, building Event objects, and dispatching them through
# the injected EventRouter. It never references any concrete handler —
# it depends solely on the router abstraction.
#
# Design principles enforced:
#   S — Single Responsibility: only handles user interaction and menu flow
#   D — Dependency Inversion:  receives the router via constructor injection
class App
  EVENT_TYPES = {
    "1" => { type: :work,     label: "work session" },
    "2" => { type: :study,    label: "study session" },
    "3" => { type: :exercise, label: "exercise session" },
    "4" => { type: :meal,     label: "meal" }
  }.freeze

  # @param router [EventRouter] the event dispatch hub
  def initialize(router)
    @router = router
  end

  # Start the interactive menu loop.
  def run
    loop do
      display_menu
      choice = gets&.chomp
      break if choice == "5"

      config = EVENT_TYPES[choice]
      unless config
        puts "Invalid option. Please try again."
        next
      end

      event = build_event(config)
      @router.dispatch(event)
    end

    puts "\nGoodbye! 👋"
  end

  private

  def display_menu
    puts "\n=== LifeTrack ==="
    puts "1. Log a work session"
    puts "2. Log a study session"
    puts "3. Log an exercise session"
    puts "4. Log a meal"
    puts "5. Exit"
    print "\nChoose an option: "
  end

  # Build an Event from user input.
  #
  # @param config [Hash] contains :type and :label for the event
  # @return [Event] the constructed event
  def build_event(config)
    print "Description: "
    description = gets&.chomp || ""

    duration = 0
    unless config[:type] == :meal
      print "Duration (minutes): "
      duration = gets&.chomp.to_i
    end

    Event.new(
      type: config[:type],
      description: description,
      duration: duration
    )
  end
end
