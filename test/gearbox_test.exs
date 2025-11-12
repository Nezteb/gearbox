defmodule GearboxTest do
  use ExUnit.Case
  doctest Gearbox

  defmodule Gear do
    defstruct name: nil, status: nil, state: nil
  end

  test ":field should be customizable" do
    gear = %Gear{status: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.status
      def set_state(struct, new_state), do: Map.put(struct, :status, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => "drive"}
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert gear.status == "drive"
  end

  test ":initial should be customizable" do
    gear = %Gear{status: nil}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.status
      def set_state(struct, new_state), do: Map.put(struct, :status, new_state)
      def initial_state, do: "drive"
      def states, do: ~w(neutral drive)
      def transitions, do: %{"neutral" => "drive", "drive" => "neutral"}
    end

    assert "drive" == GearboxMachine.initial_state()

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, "neutral")
    assert gear.status == "neutral"
  end

  test "initial state is used when struct field is nil" do
    gear = %Gear{status: nil}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.status
      def set_state(struct, new_state), do: Map.put(struct, :status, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => "drive", "drive" => "neutral"}
    end

    assert "neutral" == GearboxMachine.initial_state()

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert gear.status == "drive"
  end

  test "transition/3 works for non-structs" do
    gear = %{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(map), do: map.state
      def set_state(map, new_state), do: Map.put(map, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => "drive"}
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert gear.state == "drive"
  end

  test "transition/3 allows valid transition (not in list)" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => "drive"}
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert gear.state == "drive"
  end

  test "transition/3 allows valid transition (in list)" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => ~w(drive)}
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert gear.state == "drive"
  end

  test "transition/3 should allow wildcard input" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"*" => ~w(drive)}
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert gear.state == "drive"
  end

  test "transition/3 should allow atoms" do
    gear = %Gear{state: :neutral}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)a
      def initial_state, do: :neutral
      def transitions, do: %{neutral: :drive}
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, :drive)
    assert gear.state == :drive
  end

  test "transition/3 should allow integers" do
    gear = %Gear{state: 0}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: [0, 1]
      def initial_state, do: 0
      def transitions, do: %{0 => 1}
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, 1)
    assert gear.state == 1
  end

  test "transition/3 should allow maps" do
    gear = %Gear{state: %{name: "draft", version: 1}}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: [%{name: "draft", version: 1}, %{name: "published", version: 1}]
      def initial_state, do: %{name: "draft", version: 1}
      def transitions, do: %{%{name: "draft", version: 1} => %{name: "published", version: 1}}
    end

    assert {:ok, gear} =
             Gearbox.transition(gear, GearboxMachine, %{name: "published", version: 1})

    assert gear.state == %{name: "published", version: 1}
  end

  test "transition/3 should allow lists" do
    gear = %Gear{state: [:stopped]}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: [[:stopped], [:playing, :song1]]
      def initial_state, do: [:stopped]
      def transitions, do: %{[:stopped] => [:playing, :song1]}
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, [:playing, :song1])
    assert gear.state == [:playing, :song1]
  end

  test "transition/3 should allow wildcard destination" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => "*"}
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert gear.state == "drive"
  end

  test "transition/3 should allow wildcards" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral parking drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"*" => "*"}
    end

    with {:ok, gear} <- Gearbox.transition(gear, GearboxMachine, "parking"),
         {:ok, gear} <- Gearbox.transition(gear, GearboxMachine, "drive"),
         {:ok, gear} <- Gearbox.transition(gear, GearboxMachine, "neutral"),
         {:ok, gear} <- Gearbox.transition(gear, GearboxMachine, "parking"),
         {:ok, gear} <- Gearbox.transition(gear, GearboxMachine, "drive") do
      assert gear.state == "drive"
    end
  end

  test "transition/3 disallow invalid transition" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive parking)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => ~w(drive)}
    end

    assert {:error, msg} = Gearbox.transition(gear, GearboxMachine, "parking")
    assert msg =~ "Cannot transition from"
    assert gear.state == "neutral"
  end

  test "transition/3 disallow invalid transition (undefined input)" do
    gear = %Gear{state: "undefined"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => ~w(drive)}
    end

    assert {:error, msg} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert msg =~ "Cannot transition from"
    assert gear.state == "undefined"
  end

  test "transition/3 disallow invalid transition (undefined destination)" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => ~w(drive)}
    end

    assert {:error, msg} = Gearbox.transition(gear, GearboxMachine, "undefined")
    assert msg =~ "Cannot transition from"
    assert gear.state == "neutral"
  end

  test "transition!/3 should transition and return without tuple when valid" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => ~w(drive)}
    end

    assert %Gear{} = gear = Gearbox.transition!(gear, GearboxMachine, "drive")
    assert gear.state == "drive"
  end

  test "transition!/3 should raise error when invalid" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => ~w(drive)}
    end

    assert_raise Gearbox.InvalidTransitionError, ~r/Cannot transition from/, fn ->
      Gearbox.transition!(gear, GearboxMachine, "invalid")
    end
  end

  # Success guard is anything but {:halt, reason}
  test "guard_transition/3 when success guard should transition" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => ~w(drive)}

      def guard_transition(_struct, "neutral", _drive) do
        nil
      end
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert gear.state == "drive"
  end

  test "transition/3 should allow complex states" do
    initial_state = {:stopped, %{reason: :init}}
    target_state = {:playing, %{song: "song1", playlist: ["song1", "song2"]}}
    gear = %Gear{state: initial_state}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)

      def states,
        do: [
          {:stopped, %{reason: :init}},
          {:playing, %{song: "song1", playlist: ["song1", "song2"]}}
        ]

      def initial_state, do: {:stopped, %{reason: :init}}

      def transitions,
        do: %{
          {:stopped, %{reason: :init}} =>
            {:playing, %{song: "song1", playlist: ["song1", "song2"]}}
        }
    end

    assert {:ok, gear} = Gearbox.transition(gear, GearboxMachine, target_state)
    assert gear.state == target_state
  end

  defmodule Order do
    defstruct paid_at: nil, shipped_at: nil
  end

  test "transition/3 should work with complex state getters and setters" do
    defmodule OrderMachine do
      @behaviour Gearbox.Machine

      def get_state(%{shipped_at: shipped_at}) when not is_nil(shipped_at), do: :shipped
      def get_state(%{paid_at: paid_at}) when not is_nil(paid_at), do: :paid
      def get_state(_), do: :pending

      def set_state(struct, :paid) do
        %{struct | paid_at: NaiveDateTime.utc_now() |> NaiveDateTime.truncate(:second)}
      end

      def set_state(struct, :shipped) do
        %{struct | shipped_at: NaiveDateTime.utc_now() |> NaiveDateTime.truncate(:second)}
      end

      def set_state(struct, _), do: struct

      def states, do: [:pending, :paid, :shipped]
      def initial_state, do: :pending
      def transitions, do: %{pending: :paid, paid: :shipped}
    end

    order = %Order{}
    assert OrderMachine.get_state(order) == :pending

    {:ok, paid_order} = Gearbox.transition(order, OrderMachine, :paid)
    assert OrderMachine.get_state(paid_order) == :paid
    assert paid_order.paid_at != nil
    assert paid_order.shipped_at == nil

    {:ok, shipped_order} = Gearbox.transition(paid_order, OrderMachine, :shipped)
    assert OrderMachine.get_state(shipped_order) == :shipped
    assert shipped_order.paid_at != nil
    assert shipped_order.shipped_at != nil
  end

  test "guard_transition/3 when failed guard should not transition" do
    gear = %Gear{state: "neutral"}

    defmodule GearboxMachine do
      @behaviour Gearbox.Machine

      def get_state(struct), do: struct.state
      def set_state(struct, new_state), do: Map.put(struct, :state, new_state)
      def states, do: ~w(neutral drive)
      def initial_state, do: "neutral"
      def transitions, do: %{"neutral" => ~w(drive)}

      def guard_transition(_struct, "neutral", _drive) do
        {:halt, "The reason is you"}
      end
    end

    assert {:error, reason} = Gearbox.transition(gear, GearboxMachine, "drive")
    assert gear.state == "neutral"
    assert reason == "The reason is you"
  end
end
