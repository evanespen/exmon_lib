defmodule ExmonLib.Extractors.Basic.FS do
  @moduledoc """
  Extracts filesystem usage statistics by executing the 'df' command.
  Returns a map with device names as keys and nested maps containing blocks, used space,
  available space, usage percentage and mount point information.
  """
  
  @doc """
  Extracts filesystem usage information by running the 'df' command.

  Returns a map with device names as keys and nested maps containing:
    * :blocks - Total number of blocks
    * :used - Number of used blocks
    * :avail - Number of available blocks
    * :percent - Usage percentage
    * :mount - Mount point location
  """
  def extract() do
    
    {output, _} = System.cmd("df", [])

    output
    |> String.trim()
    |> String.split("\n")
    |> Enum.filter(fn line -> String.starts_with?(line, "/dev") end)
    |> Enum.map(fn line ->
      [name, blocks, used, avail, percent, mount] = String.split(line)
      {name, %{
        blocks: blocks |> String.to_integer,
        used: used |> String.to_integer,
        avail: avail |> String.to_integer,
        percent: percent |> String.replace("%", "") |> String.to_integer,
        mount: mount
      }}
    end)
    |> Enum.into(%{})
  end
end