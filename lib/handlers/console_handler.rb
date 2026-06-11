# frozen_string_literal: true

require_relative "../handler"

# Prints a formatted event to the terminal.
#
# ConsoleHandler is responsible for one thing only: displaying
# the event to $stdout so the user gets immediate visual feedback.
# It has no knowledge of FileHandler, StatsHandler, or any other output.
#
# Design principles enforced:
#   S — Single Responsibility: only prints to the terminal
#   L — Liskov Substitution:   interchangeable with any other Handler
class ConsoleHandler < Handler
  # Print the event to the terminal with a confirmation marker.
  #
  # @param event [Event] the life event to display
  def handle(event)
    puts "\n#{event}"
    puts "✓ Event logged."
  end
end
