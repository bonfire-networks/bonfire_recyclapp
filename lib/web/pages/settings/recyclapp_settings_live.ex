defmodule Bonfire.Recyclapp.RecyclappSettingsLive do
  use Bonfire.UI.Common.Web, :live_view

  use AbsintheClient,
    schema: Bonfire.API.GraphQL.Schema,
    action: [mode: :internal]

  alias Bonfire.UI.ValueFlows.CreateUnitLive
  alias Bonfire.Recyclapp.CreateObservablePropertyLive
  alias Bonfire.UI.ValueFlows.CreateValueCalculationLive
  alias Bonfire.Recyclapp.CreatePhenomenonLive
  alias Bonfire.UI.ValueFlows.CreateResourceSpecificationLive

  on_mount {LivePlugs, [Bonfire.UI.Me.LivePlugs.LoadCurrentUser]}

  def mount(params, session, socket) do
    settings_queries = settings_queries(socket)

    {:ok,
     assign(
       socket,
       page_title: l("Settings"),
       all_units: Bonfire.API.GraphQL.connection_nodes(e(settings_queries, :units, nil)),
       all_resources:
         Bonfire.API.GraphQL.connection_nodes(e(settings_queries, :resource_specifications, nil)),
       all_properties:
         Bonfire.API.GraphQL.connection_nodes(e(settings_queries, :observable_properties, nil)),
       all_phenomenons:
         Bonfire.API.GraphQL.connection_nodes(e(settings_queries, :observable_phenomenons, nil)),
       all_value_calculations:
         Bonfire.API.GraphQL.connection_nodes(e(settings_queries, :value_calculations, nil)),
       actions: e(settings_queries, :actions, [])
     )}
  end

  def handle_info({:add_unit, unit}, socket) do
    {:noreply,
     socket
     |> assign(all_units: [unit] ++ assigns(socket).all_units)
     |> assign_flash(:info, "Unit successfully created!")}
  end

  def handle_info({:add_resource_specification, resource}, socket) do
    {:noreply,
     socket
     |> assign(all_units: [resource] ++ assigns(socket).all_resources)
     |> assign_flash(:info, "Resource specification successfully created!")}
  end

  def handle_info({:add_property, property}, socket) do
    {:noreply,
     socket
     |> assign_flash(:info, "Property successfully created!")
     |> assign(all_properties: [property] ++ assigns(socket).all_properties)}
  end

  def handle_info({:add_phenomenon, phenomenon}, socket) do
    {:noreply,
     socket
     |> assign_flash(:info, "Phenomenon successfully created!")
     |> assign(all_phenomenons: [phenomenon] ++ assigns(socket).all_phenomenons)}
  end

  def handle_info({:add_vc, vc}, socket) do
    {:noreply,
     socket
     |> assign_flash(:info, "Value calculation successfully created!")
     |> assign(all_value_calculations: [vc] ++ assigns(socket).all_value_calculations)}
  end

  @graphql """
    {
      units(first: 100) {
        edges {
          node {
            id
            label
            symbol
          }
        }
      }
      observable_properties(first: 100) {
        edges {
          node {
            id
            note
            label
          }
        }
      }
      actions {
        id
        label
      }
      observable_phenomenons(first: 100) {
        edges {
          node {
            label
            note
            formula_quantifier
            choice_of {
              label
            }
          }
        }
      }
      resource_specifications(first: 100) {
        edges {
          node {
            id
            note
            name
            default_unit_of_effort {
              label
              id
            }
          }
        }
      }
      value_calculations(first: 100) {
        edges {
          node {
            id
            note
            name
          }
        }
      }
    }
  """

  def settings_queries(params \\ %{}, socket),
    do: liveql(socket, :settings_queries, params)
end
