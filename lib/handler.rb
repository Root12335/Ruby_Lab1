# frozen_string_literal: true

# Abstract base class for all event handlers.
#
# This class defines the contract that every handler must fulfil:
# implement the #handle(event) method. Any subclass that forgets
# to override #handle will raise a NotImplementedError at runtime,
# failing loudly rather than silently.
#
# Design principles enforced:
#   I — Interface Segregation: exactly one public method (#handle)
#   L — Liskov Substitution:   all subclasses are interchangeable
#   D — Dependency Inversion:  the EventRouter depends on this
#       abstraction, never on concrete handler classes
class Handler
  # Process an event. Subclasses MUST override this method.
  #
  # @param event [Event] the life event to handle
  # @raise [NotImplementedError] if the subclass does not implement this method
  def handle(event)
    raise NotImplementedError,
          "#{self.class} must implement the #handle(event) method"
  end
end
