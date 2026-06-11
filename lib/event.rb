# frozen_string_literal: true

# Represents a single life event logged by the user.
#
# An Event is an immutable value object that carries all the data
# every handler needs to do its job. Once created, it cannot be
# modified — this guarantees consistent state across all outputs.
#
# Fields:
#   type        - Symbol (:work, :study, :exercise, :meal)
#   description - String provided by the user
#   duration    - Integer, minutes (defaults to 0 for meals)
#   timestamp   - Time, auto-set at creation
class Event
  attr_reader :type, :description, :duration, :timestamp

  # @param type        [Symbol]  one of :work, :study, :exercise, :meal
  # @param description [String]  user-provided description of the event
  # @param duration    [Integer] duration in minutes (0 when not applicable)
  def initialize(type:, description:, duration: 0)
    @type        = type
    @description = description
    @duration    = duration
    @timestamp   = Time.now
    freeze
  end

  # Formatted string representation matching the LifeTrack display spec.
  #
  # Examples:
  #   [2026-06-03 14:51] STUDY — Deep work on Ruby SOLID principles (45 min)
  #   [2026-06-03 18:30] MEAL — Grilled chicken salad
  def to_s
    time_str = @timestamp.strftime("%Y-%m-%d %H:%M")
    label    = @type.to_s.upcase

    if @duration.positive?
      "[#{time_str}] #{label} — #{@description} (#{@duration} min)"
    else
      "[#{time_str}] #{label} — #{@description}"
    end
  end
end
