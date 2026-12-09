defmodule Bonfire.Recyclapp.RecyclappDashboardLive do
  use Bonfire.UI.Common.Web, :live_view

  use AbsintheClient,
    schema: Bonfire.API.GraphQL.Schema,
    action: [mode: :internal]

  alias Bonfire.Me.Users
  alias Bonfire.UI.Me.CreateUserLive
  alias Bonfire.Recyclapp.CreateEventLive

  declare_extension(l("EveryCycle"),
    icon: "icon-park-outline:cycle",
    emoji: "🌀",
    description: l("Circle of life.")
  )

  on_mount {LivePlugs, [Bonfire.UI.Me.LivePlugs.LoadCurrentUser]}

  def mount(params, session, socket) do
    queries = queries(socket)
    properties = Bonfire.API.GraphQL.connection_nodes(e(queries, :observable_properties, nil))

    {:ok,
     assign(
       socket,
       page_title: "Home",
       observed: [],
       all_resources:
         Bonfire.API.GraphQL.connection_nodes(e(queries, :resource_specifications, nil)),
       all_claims: claims(socket),
       all_observable_properties: properties,
       selected_property: List.first(properties)
     )}
  end

  # the claims of the donations (what the value calculation says is owed in return), newest first, as the donations were listed before
  defp claims(socket) do
    {:ok, claims} = ValueFlows.Claim.Claims.many([:default, creator: current_user(socket)])

    claims
    |> Enum.filter(& &1.triggered_by_id)
    |> Enum.sort_by(& &1.id, :desc)
    |> Enum.take(100)
    |> preload_claims()
  end

  defp preload_claims(claims) do
    Bonfire.Common.Config.repo().maybe_preload(claims,
      resource_quantity: :unit,
      resource_conforms_to: [],
      triggered_by: [resource_quantity: :unit, resource_conforms_to: []]
    )
  end

  def handle_info(
        {:add_event, %{"event" => event, "claims" => claims}},
        socket
      ) do
    {:noreply,
     socket
     |> assign_flash(:info, "Donation successfully recorded!")
     |> assign(all_claims: preload_claims(claims) ++ assigns(socket).all_claims)
     |> redirect_to("/recyclapp/success/" <> e(event, :id, ""))}
  end

  @graphql """
  {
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
    observable_properties(first: 100) {
      edges {
        node {
          id
          label
          has_choices {
            id
            label
            formula_quantifier
          }
        }
      }
    }
  }
  """

  def queries(params \\ %{}, socket), do: liveql(socket, :queries, params)
end
