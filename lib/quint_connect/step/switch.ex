defmodule QuintConnect.Step.Switch do
  @moduledoc """
  Pattern matching DSL for `QuintConnect.Step` action dispatch.

  Use lower-case action clauses directly, or string action clauses when Quint
  action names are not valid Elixir function identifiers.
  """

  @doc """
  Dispatches on `step.action_taken` and binds nondeterministic picks.

  Required picks return `{:error, {:missing_nondet, name}}` when absent.
  Optional picks end in `?` and bind `nil` when absent.
  """
  defmacro quint_switch(step, do: block) do
    step_var = Macro.unique_var(:quint_step, __MODULE__)
    parsed = block |> clauses() |> Enum.map(&parse_clause!/1)

    case_ast =
      case_ast(step_var, Enum.map(parsed, &case_clause(&1, step_var)), default_clause(parsed))

    quote do
      unquote(step_var) = unquote(step)
      unquote(case_ast)
    end
  end

  defp clauses({:__block__, _meta, clauses}), do: clauses
  defp clauses(clauses) when is_list(clauses), do: clauses
  defp clauses(clause), do: [clause]

  defp parse_clause!({:->, _meta, [[{:_, _, _}], body]}), do: {:catch_all, body}

  defp parse_clause!({:->, _meta, [pattern, body]}) when is_list(pattern) do
    {action, picks} = parse_pattern!(pattern)
    {:action, action, Enum.map(picks, &parse_pick!/1), body}
  end

  defp parse_clause!(_clause), do: raise(ArgumentError, "invalid quint_switch clause")

  defp parse_pattern!([action]) when is_binary(action), do: {action, []}
  defp parse_pattern!([name]), do: {action_name!(name), []}
  defp parse_pattern!([action, picks]) when is_binary(action), do: {action, picks}

  defp parse_pattern!([{name, _meta, picks}]) when is_list(picks),
    do: {Atom.to_string(name), picks}

  defp parse_pattern!(_pattern), do: raise(ArgumentError, "invalid quint_switch pattern")

  defp action_name!({name, _meta, context}) when is_atom(name) and not is_list(context) do
    Atom.to_string(name)
  end

  defp action_name!(_name), do: raise(ArgumentError, "invalid quint_switch action")

  defp parse_pick!({name, _meta, context} = ast) when is_atom(name) and not is_list(context) do
    raw = Atom.to_string(name)
    optional = String.ends_with?(raw, "?")
    %{ast: ast, key: String.trim_trailing(raw, "?"), optional: optional}
  end

  defp parse_pick!(_pick), do: raise(ArgumentError, "invalid quint_switch pick")

  defp case_clause({:catch_all, body}, _step_var) do
    {:->, [], [[{:_, [], __MODULE__}], body]}
  end

  defp case_clause({:action, action, picks, body}, step_var) do
    expr = bind_picks(picks, body, step_var)
    {:->, [], [[action], expr]}
  end

  defp bind_picks([], body, _step_var), do: body

  defp bind_picks([pick | rest], body, step_var) do
    bind_pick(pick, bind_picks(rest, body, step_var), step_var)
  end

  defp bind_pick(%{ast: ast, key: key, optional: true}, body, step_var) do
    quote do
      {:ok, unquote(ast)} = QuintConnect.Step.optional_nondet(unquote(step_var), unquote(key))
      unquote(body)
    end
  end

  defp bind_pick(%{ast: ast, key: key}, body, step_var) do
    quote do
      case QuintConnect.Step.nondet(unquote(step_var), unquote(key)) do
        {:ok, unquote(ast)} -> unquote(body)
        {:error, reason} -> {:error, reason}
      end
    end
  end

  defp case_ast(step_var, cases, default) do
    action = quote(do: unquote(step_var).action_taken)
    {:case, [], [action, [do: cases ++ default]]}
  end

  defp default_clause(parsed) do
    if Enum.any?(parsed, &match?({:catch_all, _body}, &1)) do
      []
    else
      action = Macro.var(:action, __MODULE__)
      body = quote(do: {:error, {:unimplemented_action, unquote(action)}})
      [{:->, [], [[action], body]}]
    end
  end
end
