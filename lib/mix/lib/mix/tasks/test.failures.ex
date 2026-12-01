# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2021 The Elixir Team

defmodule Mix.Tasks.Test.Failures do
  use Mix.Task

  @compile {:no_warn_undefined, ExUnit.FailuresManifest}
  @shortdoc "Lists recorded test failures"
  @recursive true

  @moduledoc """
  Lists the locations of tests that failed the last time they ran.

  This task reads the failure manifest without loading or running any tests.
  It prints `path:line` for each failure. Older manifests provide only the path.
  Use `mix test --failed` to rerun the recorded failures.

  For a custom `:failures_manifest_path`, use `config :ex_unit` in your project's
  Mix configuration, such as `config/test.exs` imported by `config/config.exs`.
  Settings passed to `ExUnit.start/1` in `test/test_helper.exs` apply only during
  the test run.
  """

  @impl true
  def run(_) do
    _ = Mix.Project.get!()

    shell = Mix.shell()
    shell.print_app()

    manifest_path = Mix.Tasks.Test.get_manifest_path([])

    case ExUnit.FailuresManifest.read_locations(manifest_path) do
      :all ->
        shell.info("The test suite could not be loaded. Run mix test to see the error.")

      failures when map_size(failures) == 0 ->
        shell.info("No test failures recorded")

      failures ->
        root =
          if parent = Mix.Project.parent_umbrella_project_file(),
            do: Path.dirname(parent),
            else: File.cwd!()

        failures
        |> Map.values()
        |> Enum.map(fn {file, line} -> {Path.relative_to(file, root), line} end)
        |> Enum.sort()
        |> Enum.each(fn
          {file, nil} -> shell.info(file)
          {file, line} -> shell.info("#{file}:#{line}")
        end)
    end
  end
end
