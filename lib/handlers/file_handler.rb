# frozen_string_literal: true

require_relative "../handler"

# Appends each event to a persistent log file.
#
# FileHandler is responsible for one thing only: writing the
# formatted event string to a file. It has no knowledge of
# ConsoleHandler, StatsHandler, or any other output.
#
# The log file path is injectable via the constructor,
# making this handler easy to test and configure.
#
# Design principles enforced:
#   S — Single Responsibility: only writes to a file
#   L — Liskov Substitution:   interchangeable with any other Handler
class FileHandler < Handler
  DEFAULT_LOG_PATH = "lifetrack.log"

  # @param path [String] the file path to append events to
  def initialize(path = DEFAULT_LOG_PATH)
    @path = path
  end

  # Append the event to the log file.
  #
  # @param event [Event] the life event to persist
  def handle(event)
    File.open(@path, "a") do |file|
      file.puts(event.to_s)
    end
  end
end
