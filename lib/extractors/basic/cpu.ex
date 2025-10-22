defmodule ExmonLib.Extractors.Basic.CPU do
  @moduledoc """
  Extracts CPU usage statistics and load information from the system.
  """

  defp get_cpu_values() do
    raw = File.read!("/proc/stat")
          |> String.trim
          |> String.split("\n")
          |> Enum.at(0)

    ["cpu" | values_raw] = String.split(raw)

    [user, nice, system, idle, iowait, irq, softirq, steal | _] = Enum.map(values_raw, fn v -> String.to_integer(v) end)
    %{
      user: user,
      nice: nice,
      system: system,
      idle: idle,
      iowait: iowait,
      irq: irq,
      softirq: softirq,
      steal: steal
    }
  end

  defp load() do
    {output, _} = System.cmd("uptime", [])
    [_, _, _, _, _, _, _, load1, load5, load15] = output |> String.trim |> String.split
    [load1, load5, load15] = [load1, load5, load15] |> Enum.map(fn x -> String.replace(x, ",", "") |> String.to_float end)
    [load1, load5, load15]
  end

  @doc """
  Calculates CPU usage by sampling /proc/stat values twice with 1 second interval.

  @return Map containing raw CPU counters (user, nice, system, idle, etc.) and calculated cpu_usage percentage
  """
  def extract() do

    load = load()

    values1 = get_cpu_values()
    Process.sleep(1000)
    values2 = get_cpu_values()

    total1 =  values1[:user] + values1[:nice] + values1[:system] + values1[:idle]
    total2 =  values2[:user] + values2[:nice] + values2[:system] + values2[:idle]

    idle_diff = values2[:idle] - values1[:idle]
    total_diff = total2 - total1

    Map.merge(values2, %{
      percent: 100.0 * (1.0 - (idle_diff / total_diff)) |> Float.ceil(2),
      load_1: Enum.at(load, 0),
      load_5: Enum.at(load, 1),
      load_15: Enum.at(load, 2)})
  end
end
