# frozen_string_literal: true

require_relative "../handler"

# Collects event statistics and prints a session summary on exit.
#
# StatsHandler silently accumulates events during the session.
# When the Ruby process exits, the at_exit hook fires automatically
# and prints a summary. The menu loop never calls this — it happens
# entirely through Ruby's built-in exit lifecycle.
#
# This satisfies the hard constraint: "Must fire automatically on
# exit — the menu loop must not call it."
#
# Design principles enforced:
#   S — Single Responsibility: only collects and summarises statistics
#   L — Liskov Substitution:   interchangeable with any other Handler
class StatsHandler < Handler
  def initialize
    @events = []
    at_exit { print_summary }
  end

  # Record the event for later summarisation.
  #
  # @param event [Event] the life event to track
  def handle(event)
    @events << event
  end

  private

  # Print the session summary to the terminal.
  # Called automatically by at_exit — never by the menu loop.
  def print_summary
    return if @events.empty?

    separator = "=" * 44

    puts "\n#{separator}"
    puts "  📊 LifeTrack Session Summary"
    puts separator
    puts "  Total events logged:  #{@events.size}"
    puts "  Total duration:       #{total_duration} min"
    puts ""
    puts "  Breakdown by type:"

    type_counts.each do |type, count|
      duration = type_duration(type)
      puts "    %-10s %d event(s), %d min" % [type.to_s.capitalize, count, duration]
    end

    puts separator
  end

  # @return [Integer] total duration across all events
  def total_duration
    @events.sum(&:duration)
  end

  # @return [Hash{Symbol => Integer}] count of events per type
  def type_counts
    @events.group_by(&:type).transform_values(&:size)
  end

  # @param type [Symbol] the event type to total
  # @return [Integer] total duration for a given event type
  def type_duration(type)
    @events.select { |e| e.type == type }.sum(&:duration)
  end
end
