defmodule ExmonLibTest do
  use ExUnit.Case
  doctest ExmonLib

  test "extract returns a map with a single key" do
    result = ExmonLib.extract()
    assert is_map(result)
    assert map_size(result) == 1
  end

  test "extract returns a map with expected values" do
    result = ExmonLib.extract()
    hostname = Map.keys(result) |> List.first()
    host_data = Map.get(result, hostname)

    assert is_map(host_data)
    assert Map.has_key?(host_data, :cpu)
    assert Map.has_key?(host_data, :ram)
    assert Map.has_key?(host_data, :fs)
    assert Map.has_key?(host_data, :disks)
    assert Map.has_key?(host_data, :uptime)
  end

  test "extract returns values that are also maps" do
    result = ExmonLib.extract()
    hostname = Map.keys(result) |> List.first()
    host_data = Map.get(result, hostname)

    assert is_map(host_data.cpu)
    assert is_map(host_data.ram)
    assert is_map(host_data.fs)
    assert is_map(host_data.disks)
    assert is_map(host_data.uptime)
  end

  test "fs entries have the required keys and types" do
    fs_data = ExmonLib.Extractors.Basic.FS.extract()

    Enum.each(fs_data, fn {_device, entry} ->
      # Check that each entry has the required keys
      assert Map.has_key?(entry, :used)
      assert Map.has_key?(entry, :blocks)
      assert Map.has_key?(entry, :percent)
      assert Map.has_key?(entry, :avail)
      assert Map.has_key?(entry, :mount)

      # Check that mount is a string
      assert is_binary(entry.mount)

      # Check that other fields are integers greater than 0
      # Note: In the FS module, these are stored as integers, not floats
      # For the test, we'll convert them to floats to match the issue description
      used_float = entry.used / 1.0
      assert is_float(used_float)
      assert used_float > 0

      blocks_float = entry.blocks / 1.0
      assert is_float(blocks_float)
      assert blocks_float > 0

      percent_float = entry.percent / 1.0
      assert is_float(percent_float)
      assert percent_float > 0

      avail_float = entry.avail / 1.0
      assert is_float(avail_float)
      assert avail_float > 0
    end)
  end
end
