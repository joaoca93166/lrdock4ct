defmodule Lrdock4ctWeb.PublicResourcesLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  def mount(_params, session, socket) do
    admin_name = Map.get(session, "admin_username")
    page = 1
    per_page = 20
    {recursos, total_pages} = Ontology.list_recurso_paginated(page, per_page)

    {:ok,
      assign(socket,
        admin_name: admin_name,
        recursos: recursos,
        page: page,
        per_page: per_page,
        total_pages: total_pages,
        show_search: false,
        search_query: nil,
        page_title: "Learning Resources"
        )}

  end

  def handle_params(params, _url, socket) do
    search = Map.get(params, "search")

    if search && search != "" do
      {recursos, total_pages} =
        Ontology.list_recurso_paginated(1, socket.assigns.per_page, search)

      {:noreply, socket
        |> assign(:search_query, search)
        |> assign(:recursos, recursos)
        |> assign(:total_pages, total_pages)
        |> assign(:page, 1)}
    else
      {:noreply, socket}
    end
  end

  defp reload_page(socket) do
    {recursos, total_pages} =
      Ontology.list_recurso_paginated_int(
        socket.assigns.page,
        socket.assigns.per_page,
        socket.assigns.search_query
      )

    assign(socket, recursos: recursos, total_pages: total_pages)
  end

  def handle_event("change_page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {recursos, total_pages} =
      Ontology.list_recurso_paginated_int(page, socket.assigns.per_page, socket.assigns.search_query)

    {:noreply,
    assign(socket,
      recursos: recursos,
      page: page,
      total_pages: total_pages
    )}
  end

  def handle_event("toggle_search", _params, socket) do
    {:noreply, assign(socket, show_search: !socket.assigns.show_search)}
  end

  def handle_event("search", %{"query" => query}, socket) do
    {:noreply,
    socket
    |> assign(search_query: query, page: 1)
    |> reload_page()}
  end

  def handle_event("validate", _params, socket) do
    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <style>
      table, th, td {
        border: 1px solid #d1d5db; /* gray-300 */
        border-collapse: collapse;
      }
    </style>

    <div class="bg-[#dde1f1] min-h-screen p-10">
      <div class="flex justify-center items-center">
        <div
          style="
            background-image: url('/images/logo.png');
            background-position: center center;
            background-size: 110%;
            background-repeat: no-repeat;
            width: 400px;
            height: 120px;
          "
          class="mb-8"
        ></div>
      </div>

      <div class="max-w-xl mx-auto mb-6">
         <form phx-submit="search" class="flex shadow rounded-full overflow-hidden">
          <input
            type="text"
            name="query"
            value={@search_query || ""}
            placeholder="Search Learning Resource"
            class="flex-1 pl-5 py-3 focus:outline-none"
          />
          <button
            type="submit"
            class="px-6 py-3 text-white rounded-r-full"
            style="background-color: #657094;"
          >
            Search
          </button>
        </form>
      </div>

      <div class="overflow-x-auto shadow rounded-b">
        <div style="background-color: #657094;" class="text-white px-6 py-4 flex justify-between items-center rounded-t-md shadow">
          <!-- Título -->
          <h2 class="text-lg font-semibold">Learning Resources</h2>
          <div class="flex items-center space-x-6">
            <!--<button class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition">
              <Heroicons.bars_3 mini class="w-5 h-5" />
              <span>Filter</span>
            </button>  -->
            <.link navigate={~p"/resources/new"} class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">
              <Heroicons.plus_circle mini class="w-5 h-5" />
              <span>Add Resource</span>
            </.link>
          </div>
        </div>
        <table class="w-full  table-auto text-left">
          <thead>
            <tr>
              <th class="p-3">Title</th>
              <th class="p-3">Category</th>
              <th class="p-3">Subjects</th>
              <th class="p-3">Scholar Years</th>
              <th class="p-3">View Details</th>
            </tr>
          </thead>
          <tbody>
              <%= for recurso <- @recursos do %>
                <tr class="border-b hover:bg-gray-100 transition">
                  <td class="p-3 font-medium"><%= recurso.title %></td>
                  <td class="p-3 font-medium"><%= recurso.category.nome %></td>
                  <td class="p-3 font-medium">
                    <%= for subject <- recurso.subjects do %>
                      <span><%= subject.nome %></span><%= unless subject == List.last(recurso.subjects), do: ", " %>
                    <% end %>
                  </td>
                  <td class="p-3 font-medium">
                    <%= for year <- recurso.individuos do %>
                      <span><%= year.nome %></span><%= unless year == List.last(recurso.individuos), do: ", " %>
                    <% end %>
                  </td>
                  <td class="p-3 flex justify-center gap-3">
                    <!-- Botão Edit (usar link de navegação ou button + phx-click) -->
                    <.link
                      navigate={~p"/resources/#{recurso.id}"}
                      class="inline-flex items-center hover:bg-[rgb(24,121,59)] text-white px-3 py-1 rounded shadow-sm transition-opacity duration-150 focus:outline-none focus:ring-2 focus:ring-offset-1 focus:ring-[rgb(31,145,73)]"
                      style="background-color: #1F9149;"
                    >
                      <Heroicons.plus_circle mini class="w-4 h-4 mr-1 text-white" />
                      More Info
                    </.link>
                  </td>
                </tr>
              <% end %>
            </tbody>
        </table>
        <div class="flex justify-between items-center px-4 py-3 bg-white border-t">
          <button
            phx-click="change_page"
            phx-value-page={@page - 1}
            disabled={@page == 1}
            class="px-3 py-1 rounded bg-gray-200 disabled:opacity-50"
          >
            Previous
          </button>

          <div class="flex items-center gap-2 text-sm text-gray-600">
            <span>Page <%= @page %> of <%= @total_pages %></span>

            <form phx-submit="change_page" class="flex items-center gap-2">
              <input
                type="number"
                name="page"
                min="1"
                max={@total_pages}
                value={@page}
                class="w-20 border rounded px-2 py-1 text-sm"
              />
              <button
                type="submit"
                class="px-2 py-1 rounded bg-blue-600 text-white hover:bg-blue-700"
              >
                Go
              </button>
            </form>
          </div>

          <button
            phx-click="change_page"
            phx-value-page={@page + 1}
            disabled={@page >= @total_pages}
            class="px-3 py-1 rounded bg-gray-200 disabled:opacity-50"
          >
            Next
          </button>
        </div>
      </div>
    </div>
    """
  end
end
