defmodule QuintConnect.ITFTest do
  use ExUnit.Case, async: true

  alias QuintConnect.ITF.{Trace, Value}

  test "normalizes ITF values" do
    value = %{
      "#map" => [
        [%{"#bigint" => "1"}, %{"tag" => "Some", "value" => %{"#tup" => [1, 2]}}],
        ["items", %{"#set" => [%{"#bigint" => "2"}]}]
      ]
    }

    assert {:ok, normalized} = Value.normalize(value)
    assert normalized[1] == %{"tag" => "Some", "value" => {1, 2}}
    assert normalized["items"] == MapSet.new([2])
  end

  test "decodes trace states with normalized values" do
    json = ~s({"states":[{"x":{"#bigint":"123"}}],"vars":["x"],"loop":null})

    assert {:ok, trace} = Trace.decode(json)
    assert trace.vars == ["x"]
    assert trace.states == [%{"x" => 123}]
  end

  test "detects MBT metadata in trace vars" do
    json = ~s({"vars":["x","mbt::actionTaken","mbt::nondetPicks"],"states":[],"loop":null})

    assert {:ok, trace} = Trace.decode(json)
    assert Trace.mbt?(trace)
  end

  test "loads trace file" do
    path = "test/fixtures/traces/counter.itf.json"

    assert {:ok, trace} = Trace.from_file(path)
    assert length(trace.states) == 2
  end
end
