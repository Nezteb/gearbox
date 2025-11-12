# For doctests
defmodule Gearbox.OrderMachine do
  @moduledoc false

  @behaviour Gearbox.Machine

  def get_state(struct), do: struct.status
  def set_state(struct, new_state), do: Map.put(struct, :status, new_state)
  def states, do: ~w(pending_payment cancelled paid pending_collection refunded fulfilled)
  def initial_state, do: "pending_payment"

  def transitions do
    %{
      "pending_payment" => ~w(cancelled paid),
      "paid" => ~w(pending_collection refunded)
    }
  end
end
