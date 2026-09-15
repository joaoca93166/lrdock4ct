defmodule Lrdock4ctWeb.AdminDashboards.AdminScholaryearsLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  on_mount {Lrdock4ctWeb.LiveAuth, :require_auth}

  def mount(_params, _session, socket) do
    page = 1
    per_page = 10

    {individuos, total_pages} = Ontology.list_individuo_paginated(page, per_page)

    {:ok,
     assign(socket,
       individuos: individuos,
       page: page,
       per_page: per_page,
       total_pages: total_pages,
       editing_id: nil,
       edited_nome: nil,
       editing_individual: nil,
       adding: false,
       confirm_delete_id: nil,
       confirm_delete_name: nil,
       show_search: false,
       search_query: nil,
       layer_filter: nil,
       show_flash_model: nil,
       username: "Admin"
     )}
  end

  defp reload_page(socket) do
    {individuos, total_pages} =
      Ontology.list_individuo_paginated(
        socket.assigns.page,
        socket.assigns.per_page,
        socket.assigns.layer_filter,
        socket.assigns.search_query
      )

    assign(socket, individuos: individuos, total_pages: total_pages)
  end

  def handle_event("change_page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {individuos, total_pages} =
      Ontology.list_individuo_paginated(
        page,
        socket.assigns.per_page,
        socket.assigns.layer_filter,
        socket.assigns.search_query
      )

    {:noreply,
    assign(socket,
      individuos: individuos,
      page: page,
      total_pages: total_pages
    )}
  end

  def handle_event("filter", %{"layer" => ""}, socket) do
    socket =
      socket
      |> assign(layer_filter: nil, page: 1)
      |> reload_page()

    {:noreply, socket}
  end

  def handle_event("filter", %{"layer" => layer}, socket) do
    layer = String.to_integer(layer)

    socket =
      socket
      |> assign(layer_filter: layer, page: 1)
      |> reload_page()

    {:noreply, socket}
  end

  def handle_event("show_add", _, socket) do
    {:noreply, assign(socket, :adding, true)}
  end

  def handle_event("cancel_add", _, socket) do
    {:noreply, assign(socket, :adding, false)}
  end

  def handle_event("save_individuo", %{"nome" => nome, "camada" => camada}, socket) do

    case Ontology.create_individuo(%{"nome" => nome, "camada" => camada}) do
      {:ok, _} ->
        {:noreply,
        socket
        |> assign(:adding, false)
        |> reload_page()
        |> put_flash(:info, "Individual #{nome} from layer #{camada} was successfully added to the database!")
        |> assign(:show_flash_model, "ok")}

      {:error, _changeset} ->
        {:noreply,
        socket
        |> assign(:adding, false)
        |> put_flash(:info, "Error: The individual #{nome} from layer #{camada} already exists or is invalid")
        |> assign(:show_flash_model, "er")}
    end
  end

  def handle_event("edit", %{"id" => id}, socket) do
    individuo = Enum.find(socket.assigns.individuos, &("#{&1.id}" == id))
    {:noreply, assign(socket, editing_id: individuo.id, edited_nome: individuo.nome, editing_individual: individuo)}
  end

  def handle_event("cancel_edit", _, socket) do
    {:noreply, assign(socket, editing_id: nil, edited_nome: nil, editing_individual: nil)}
  end

  def handle_event("save_edit", %{"_id" => id, "nome" => nome, "camada" => camada}, socket) do

    individuo = Ontology.get_individuo(id)
    old_name = individuo.nome
    old_layer = individuo.camada
    case Ontology.update_individuo(individuo, %{nome: nome, camada: camada}) do
      {:ok, _} ->
        {:noreply,
         socket
         |> reload_page()
         |> put_flash(:info, "Individual #{old_name} from layer #{old_layer} was successfully updated to #{nome} from layer #{camada}!")
         |> assign(:editing_id, nil)
         |> assign(:edited_nome, nil)
         |> assign(:editing_individual, nil)
         |> assign(:adding, false)
         |> put_flash(:info, "Ano atualizado com sucesso!")}

      {:error, _} ->
        {:noreply, socket
          |> assign(:editing_id, nil)
          |> assign(:edited_nome, nil)
          |> assign(:editing_individual, nil)
          |> assign(:adding, false)
          |> put_flash( :info, "Error updating #{old_name} from layer #{old_layer} to #{nome} from layer #{camada}")
          |> assign(:show_flash_model, "er" )}
    end
  end

  def handle_event("update_nome", %{"nome" => nome}, socket) do
    {:noreply, assign(socket, :edited_nome, nome)}
  end

  def handle_event("ask_delete", %{"id" => id}, socket) do
    individuo = Enum.find(socket.assigns.individuos, &("#{&1.id}" == id))
    {:noreply, assign(socket, confirm_delete_id: id, confirm_delete_name: individuo.nome)}
  end

  # Quando clicas "Delete"
  def handle_event("delete", %{"id" => id}, socket) do
    individuo = Ontology.get_individuo(id)
    name = individuo.nome
    layer = individuo.camada
    case Ontology.delete_individuo(individuo) do
      {:ok, _} ->
        {:noreply,
        socket
        |> assign(confirm_delete_id: nil, confirm_delete_name: nil)
        |> put_flash( :info, "Individual #{name} from layer #{layer} was deleted successfully.")
        |> assign(:show_flash_model, "ok" )
        |> reload_page()}
      {:error, :used_in_triples} ->
        {:noreply,
        socket
        |> assign(confirm_delete_id: nil, confirm_delete_name: nil)
        |> put_flash( :info, "It was not possible to delete #{name} from layer #{layer} because it is being used in a triple.")
        |> assign(:show_flash_model, "er" )}
      {:error, _} ->
        {:noreply,
        socket
        |> assign(confirm_delete_id: nil, confirm_delete_name: nil)
        |> put_flash( :info, "It was not possible to delete #{name} from layer #{layer}.")
        |> assign(:show_flash_model, "er" )}
    end
  end

  def handle_event("close_flash_model", _, socket) do
    {:noreply, assign(socket, show_flash_model: nil)}
  end

  def handle_event("cancel_delete", _, socket) do
    {:noreply, assign(socket, confirm_delete_id: nil, confirm_delete_name: nil)}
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

  def render(assigns) do
    ~H"""
    <div class="flex h-screen">
      <!-- Sidebar -->
      <aside class="bg-[#14264B] text-white w-64 flex flex-col items-start px-4 py-6">
        <nav class="space-y-4">
          <.link navigate={~p"/admin/dashboard"} class="flex items-center space-x-2 hover:underline"><Heroicons.pencil class="w-5 y-5"/><span>Resources</span></.link>
          <.link navigate={~p"/admin/dashboard/categories"} class="flex items-center space-x-2 hover:underline"><Heroicons.star class="w-5 y-5"/><span>Categories</span></.link>
          <.link navigate={~p"/admin/dashboard/courses"} class="flex items-center space-x-2 hover:underline"><Heroicons.book_open class="w-5 y-5"/><span>Subjects</span></.link>
          <.link navigate={~p"/admin/dashboard/individuals"} class="flex items-center space-x-2 hover:underline"><Heroicons.calendar class="w-5 y-5"/><span>Individuals</span></.link>
          <.link navigate={~p"/admin/dashboard/languages"} class="flex items-center space-x-2 hover:underline"><Heroicons.microphone class="w-5 y-5"/><span>Languages</span></.link>
          <.link navigate={~p"/admin/dashboard/concepts"} class="flex items-center space-x-2 hover:underline"><Heroicons.light_bulb class="w-5 y-5"/><span>Concepts</span></.link>
          <.link navigate={~p"/admin/dashboard/relations"} class="flex items-center space-x-2 hover:underline"><Heroicons.link class="w-5 y-5"/><span>Relations</span></.link>
          <.link navigate={~p"/admin/dashboard/triples"} class="flex items-center space-x-2 hover:underline"><Heroicons.cube class="w-5 y-5"/><span>Triples</span></.link>
        </nav>
      </aside>

      <!-- Main content -->
      <main class="flex-1 bg-[#ECEFF9] p-10 overflow-y-auto">
        <div class="overflow-x-auto shadow rounded-b">
          <!-- Header -->
          <div style="background-color: #657094;" class="text-white px-6 py-4 flex justify-between items-center rounded-t-md shadow">
            <!-- Título -->
            <h2 class="text-lg font-semibold">Individuals</h2>
            <div class="flex items-center space-x-6">
              <button
                phx-click="toggle_search"
                class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition"
              >
                <Heroicons.magnifying_glass mini class="w-5 h-5" />
                <span>Search</span>
              </button>
              <%= if @current_role == :admin do %>
                <button phx-click="show_add" class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">
                  <Heroicons.plus_circle mini class="w-5 h-5" />
                  <span>Add Individual</span>
                </button>
              <% end %>
            </div>
          </div>
          <%= if @show_search do %>
            <div class="px-6 py-3 bg-white border-b">
              <form phx-submit="search" class="flex gap-3">
                <input
                  type="text"
                  name="query"
                  value={@search_query || ""}
                  placeholder="Search individual by name..."
                  class="flex-1 border rounded px-3 py-2"
                />
                <button
                  type="submit"
                  class="px-4 py-2 rounded text-white"
                  style="background-color: #657094;"
                >
                  Search
                </button>
              </form>
            </div>
          <% end %>
          <div class="flex w-full gap-2 px-4 py-3 bg-white border-b">
            <button
              phx-click="filter"
              phx-value-layer=""
              class={
                "flex-1 py-2 rounded font-medium transition " <>
                if @layer_filter == nil,
                  do: "bg-blue-600 text-white",
                  else: "bg-gray-200 hover:bg-gray-300"
              }
              style={if @layer_filter == nil,
                  do: "background-color: #657094;"}
            >
              All
            </button>

            <%= for camada <- 1..4 do %>
              <button
                phx-click="filter"
                phx-value-layer={camada}
                class={
                  "flex-1 py-2 rounded font-medium transition " <>
                  if @layer_filter == camada,
                    do: "bg-blue-600 text-white",
                    else: "bg-gray-200 hover:bg-gray-300"
                }
                style={if @layer_filter == camada,
                  do: "background-color: #657094;"}
              >
                Layer <%= camada %>
              </button>
            <% end %>
          </div>
          <table class="w-full bg-white table-auto text-left">
            <thead style="background-color: #dbe1f5;">
              <tr class="text-gray-700">
                <th class="p-3">Individual</th>
                <th class="p-3">Layer</th>
                <%= if @current_role == :admin do %>
                  <th class="p-3 text-center">Actions</th>
                <% end %>
              </tr>
            </thead>
            <tbody>
              <%= for individuo <- @individuos do %>
                <tr class="border-b hover:bg-gray-100 transition">
                  <td class="p-3 font-medium"><%= individuo.nome %></td>
                  <td class="p-3 font-medium"><%= individuo.camada %></td>
                  <%= if @current_role == :admin do %>
                    <td class="p-3 flex justify-center gap-3">
                      <button
                        phx-click="edit"
                        phx-value-id={individuo.id}
                        class="inline-flex items-center hover:bg-[rgb(24,121,59)] text-white px-3 py-1 rounded shadow-sm transition-opacity duration-150 focus:outline-none focus:ring-2 focus:ring-offset-1 focus:ring-[rgb(31,145,73)]"
                        style="background-color: #1F9149;"
                      >
                        <Heroicons.pencil_square mini class="w-4 h-4 mr-1 text-white" />
                        Edit
                      </button>
                      <button
                        phx-click="ask_delete"
                        phx-value-id={individuo.id}
                        class="inline-flex items-center hover:bg-[rgb(183,28,28)] text-white px-3 py-1 rounded"
                        style="background-color: rgb(217,45,32)"
                      >
                        <Heroicons.trash mini class="w-4 h-4 mr-1 text-white" />
                        <span>Remove</span>
                      </button>
                    </td>
                  <% end %>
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
      </main>
    </div>
    <%= if @confirm_delete_id do %>
      <div class="fixed inset-0 z-50 bg-black/50"></div>

      <!-- Modal -->
      <div class="fixed inset-0 z-50 flex items-center justify-center">
        <div class="relative bg-white w-full max-w-xl rounded-2xl shadow-2xl p-6">

          <!-- Close (X) -->
          <button
            phx-click="cancel_delete"
            class="absolute top-4 right-4 text-gray-400 hover:text-gray-600"
          >
            ✕
          </button>

          <!-- Header -->
          <div class="flex items-start gap-4">
            <!-- Icon -->
            <div class="flex items-center justify-center w-12 h-12 rounded-full bg-red-100">
              <Heroicons.trash class="w-6 h-6 text-red-600" />
            </div>

            <!-- Text -->
            <div>
              <h3 class="text-lg font-semibold text-gray-900">
                Delete Individual?
              </h3>
              <p class="mt-1 text-base text-gray-500">
                Are you sure you want to delete the Scholar Year
                <b><%= @confirm_delete_name %></b>?
                This action cannot be undone.
              </p>
            </div>
          </div>

          <!-- Actions -->
          <div class="mt-6 flex justify-end gap-3">
            <button
              phx-click="cancel_delete"
              class="px-4 py-2 rounded-lg border border-gray-300 text-gray-700 hover:bg-gray-100"
            >
              Cancel
            </button>

            <button
              phx-click="delete"
              phx-value-id={@confirm_delete_id}
              class="px-4 py-2 rounded-lg bg-red-600 text-white hover:bg-red-700"
            >
              Delete
            </button>
          </div>
        </div>
      </div>
    <% end %>
    <%= if @adding or @editing_id do %>
      <!-- Background -->
      <div class="fixed inset-0 z-40 bg-black/50 pointer-events-none"></div>

      <!-- Modal -->
      <div class="fixed inset-0 z-50 flex items-center justify-center pointer-events-auto">
        <div class="relative bg-white w-full max-w-3xl rounded-2xl shadow-2xl p-6">

          <!-- Close -->
          <button
            phx-click={if @editing_id, do: "cancel_edit", else: "cancel_add"}
            class="absolute top-4 right-4 text-gray-400 hover:text-gray-600"
          >
            ✕
          </button>

          <!-- Header -->
          <h3 class="text-lg font-semibold text-gray-900 mb-4">
            <%= if @editing_id, do: "Edit Individual", else: "Add Individual" %>
          </h3>

          <!-- FORM -->
          <form
            phx-submit={if @editing_id, do: "save_edit", else: "save_individuo"}
            class="grid grid-cols-2 gap-4 items-end"
          >
            <input type="hidden" name="_id" value={@editing_id} />

            <input
              type="text"
              name="nome"
              value={@edited_nome}
              class="border rounded px-2 py-1 flex-1"
              phx-debounce="300"
              placeholder="Scholar Year..."
            />

            <select name="camada" class="rounded-md border px-2 py-2 text-sm">
              <%= for camada <- 1..4 do %>
                <option value={camada}
                  selected={@editing_id && @editing_individual.camada == camada}>
                  <%= camada %>
                </option>
              <% end %>
            </select>

            <!-- BUTTONS -->
            <div class="col-span-4 flex justify-end gap-3 mt-4">
              <button
                type="button"
                phx-click={if @editing_id, do: "cancel_edit", else: "cancel_add"}
                class="px-4 py-2 rounded border"
              >
                Cancel
              </button>

              <button
                type="submit"
                class="px-4 py-2 rounded bg-green-700 text-white"
              >
                Save
              </button>
            </div>

          </form>
        </div>
      </div>
    <% end %>
    <%= if @show_flash_model do %>
      <!-- Background -->
      <div class="fixed inset-0 z-40 bg-black/50 pointer-events-none"></div>

      <!-- Modal -->
      <div class="fixed inset-0 z-50 flex items-center justify-center pointer-events-auto">
        <div class="relative bg-white w-full max-w-3xl rounded-2xl shadow-2xl p-6">

          <!-- Close -->
          <button
            phx-click="close_flash_model"
            class="absolute top-4 right-4 text-gray-400 hover:text-gray-600"
          >
            ✕
          </button>

          <!-- Header -->
          <div class="flex items-start gap-4">
            <!-- Icon -->
            <div class={if @show_flash_model == "er", do: "flex items-center justify-center w-12 h-12 rounded-full bg-red-100",  else: "flex items-center justify-center w-12 h-12 rounded-full bg-green-100"}>
              <Heroicons.information_circle class={if @show_flash_model == "er", do: "w-6 h-6 text-red-600",  else: "w-6 h-6 text-green-600"}/>
            </div>
            <div>
              <h3 class="text-lg font-semibold text-gray-900">
                <%= if @show_flash_model == "er", do: "Error!", else: "Success!" %>
              </h3>
              <div class="text-lg text-black">
                <%= for {type, msg} <- @flash do %>
                  <div class={"flash flash-#{type}"}>
                    <%= msg %>
                  </div>
                <% end %>
              </div>
            </div>
          </div>
            <!-- BUTTONS -->
          <div class="col-span-4 flex justify-end gap-3 mt-4">
            <button
              phx-click="close_flash_model"
              class="px-4 py-2 rounded bg-green-700 text-white"
            >
              OK
            </button>
          </div>
        </div>
      </div>
    <% end %>
    """
  end
end
