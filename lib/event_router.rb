# frozen_string_literal: true

require_relative "handler"

# The Observer hub that dispatches events to all registered handlers.
#
# EventRouter holds an array of Handler objects and calls #handle(event)
# on each one whenever an event is dispatched. It never references any
# concrete handler class — it depends solely on the Handler abstraction.
#
# Design principles enforced:
#   S — Single Responsibility: only manages handler registration and dispatch
#   O — Open/Closed:           new outputs are added by registering new handlers,
#                              not by editing this class
#   D — Dependency Inversion:  depends on Handler (abstraction), never on
#                              ConsoleHandler, FileHandler, etc. (concretions)
class EventRouter
  def initialize
    @handlers = []
  end

  # Register a handler to receive future events.
  #
  # @param handler [Handler] a concrete handler instance
  # @raise [ArgumentError] if the argument is not a Handler subclass
  def register(handler)
    unless handler.is_a?(Handler)
      raise ArgumentError,
            "Expected a Handler, got #{handler.class}"
    end

    @handlers << handler
  end

  # Dispatch an event to all registered handlers.
  #
  # Each handler's #handle method is called in registration order.
  # Handlers are independent — none knows the others exist.
  #
  # @param event [Event] the life event to broadcast
  def dispatch(event)
    @handlers.each { |handler| handler.handle(event) }
  end
end
