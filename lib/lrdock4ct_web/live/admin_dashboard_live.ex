defmodule Lrdock4ctWeb.AdminDashboardLive do
alias Lrdock4ct.Ontology
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  on_mount {Lrdock4ctWeb.LiveAuth, :require_auth}

  # Fallback se não for passado
  def mount(_params, session, socket) do
    page = 1
    per_page = 10
    {recursos, total_pages} = Ontology.list_recurso_paginated(page, per_page)


    {:ok, socket
      |> assign(
          username: session["admin_username"] || "Admin",
          recursos: recursos,
          page: page,
          per_page: per_page,
          total_pages: total_pages,
          load_onto_layer: false,
          show_search: false,
          search_query: nil,
          show_flash_model: nil,
          selected_camada: "1",
          confirm_delete_id: nil,
          confirm_delete_resource: nil,
          current_account_id: session["account_id"],
          resources_filter: nil)
      |> allow_upload(:file,
          accept: ~w(.txt),
          max_entries: 1
      )}
  end

  defp reload_page(socket) do
    {recursos, total_pages} =
      Ontology.list_recurso_paginated(
        socket.assigns.page,
        socket.assigns.per_page,
        socket.assigns.search_query,
        nil,
        [],
        socket.assigns.resources_filter
      )

    assign(socket, recursos: recursos, total_pages: total_pages)
  end

  def handle_event("change_page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {recursos, total_pages} =
      Ontology.list_recurso_paginated(page, socket.assigns.per_page, socket.assigns.search_query)

    {:noreply,
    assign(socket,
      recursos: recursos,
      page: page,
      total_pages: total_pages
    )}
  end

  def handle_event("filter", %{"resource_filter" => ""}, socket) do
    socket =
      socket
      |> assign(resources_filter: nil, page: 1)
      |> reload_page()

    {:noreply, socket}
  end

  def handle_event("filter", %{"resource_filter" => res_filter}, socket) do
    account_id = socket.assigns[:current_account_id]

    socket =
      socket
      |> assign(resources_filter: account_id, page: 1)
      |> reload_page()

    {:noreply, socket}
  end

  def handle_event("ask_delete", %{"id" => id}, socket) do
    recurso = Ontology.get_recurso(id)
    {:noreply, assign(socket, confirm_delete_id: id, confirm_delete_resource: recurso)}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    recurso = Ontology.get_recurso(id)
    case Ontology.delete_recurso(recurso) do
      {:ok, _} ->
        {:noreply,
        socket
        |> assign(confirm_delete_id: nil, confirm_delete_resource: nil)
        |> put_flash( :info, "Learning Resource #{recurso.title} was deleted successfully.")
        |> assign(:show_flash_model, "ok" )
        |> reload_page()}
      {:error, _} ->
        {:noreply,
        socket
        |> assign(confirm_delete_id: nil, confirm_delete_resource: nil)
        |> put_flash( :info, "It was not possible to delete the Learning Resource #{recurso.title}.")
        |> assign(:show_flash_model, "er" )}
    end
  end

  def handle_event("cancel_delete", _, socket) do
    {:noreply, assign(socket, confirm_delete_id: nil, confirm_delete_resource: nil)}
  end

  def handle_event("close_flash_model", _, socket) do
    {:noreply, assign(socket, show_flash_model: nil)}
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

  def handle_event("load_ontology", _params, socket) do
    {:noreply, assign(socket, load_onto_layer: true)}
  end

  def handle_event("cancel_load", _, socket) do
    {:noreply, assign(socket, load_onto_layer: false)}
  end

  def handle_event("ontology_file", %{"camada" => camada}, socket) do
    upload_dir = "priv/static/uploads"
    File.mkdir_p!(upload_dir)

    uploaded_files =
      consume_uploaded_entries(socket, :file, fn %{path: path}, entry ->
        dest = Path.join(upload_dir, entry.client_name)
        File.cp!(path, dest)
        {:ok, dest}
      end)

    script_path =
      :lrdock4ct
      |> :code.priv_dir()
      |> Path.join("scripts/lerOnto.py")

    Enum.each(uploaded_files, fn file_path ->
      #file_name = Path.basename(file_path)
      {output, status} =
        System.cmd("python3", [
          script_path,
          file_path,
          camada
        ])
      IO.inspect(output)

      if status != 0 do
        IO.puts("Erro ao carregar ontologia")
      end
    end)

    {:noreply,
      socket
      |> assign(load_onto_layer: false)
      |> put_flash(:info, "Ontology loaded sucessfully!")
      |> assign(:show_flash_model, "ok" )}
  end

  def handle_event("validate_upload", %{"camada" => camada}, socket) do
    {:noreply, assign(socket, selected_camada: camada)}
  end


  def render(assigns) do
    ~H"""
    <div class="flex h-screen">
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

      <main class="flex-1 bg-[#ECEFF9] p-10 overflow-y-auto">
        <div class="overflow-x-auto shadow rounded-b">
          <div style="background-color: #657094;" class="text-white px-6 py-4 flex justify-between items-center rounded-t-md shadow">
            <!-- Título -->
            <h2 class="text-lg font-semibold">Learning Resources</h2>
            <div class="flex items-center space-x-6">
              <button
                phx-click="toggle_search"
                class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition"
              >
                <Heroicons.magnifying_glass mini class="w-5 h-5" />
                <span>Search</span>
              </button>
              <.link href={~p"/resources/new"} class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">
                <Heroicons.plus_circle mini class="w-5 h-5" />
                <span>Add Resource</span>
              </.link>
              <%= if @current_role == :admin do %>
                <button
                  phx-click="load_ontology" class="flex items-center hover:bg-yellow-700 text-white px-4 py-2 rounded transition" style="background-color: #ded759;">
                  <Heroicons.arrow_up_tray mini class="w-5 h-5" />
                  <span>Load Ontology Layer</span>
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
                  placeholder="Search Resource by name..."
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
              phx-value-resource_filter=""
              class={
                "flex-1 py-2 rounded font-medium transition " <>
                if @resources_filter == nil,
                  do: "bg-blue-600 text-white",
                  else: "bg-gray-200 hover:bg-gray-300"
              }
              style={if @resources_filter == nil, do: "background-color: #657094;"}
            >
              All
            </button>

            <button
              phx-click="filter"
              phx-value-resource_filter="mine"
              class={
                "flex-1 py-2 rounded font-medium transition " <>
                if @resources_filter,
                  do: "bg-blue-600 text-white",
                  else: "bg-gray-200 hover:bg-gray-300"
              }
              style={if @resources_filter, do: "background-color: #657094;"}
            >
              My Resources
            </button>
          </div>

          <table class="w-full  bg-white table-auto text-left">
            <thead style="background-color: #dbe1f5;">
              <tr>
                <th class="p-3">Title</th>
                <th class="p-3">Category</th>
                <th class="p-3">Scholar Years</th>
                <%= if @current_role == :admin || @resources_filter do %>
                  <th class="p-3 text-center">Actions</th>
                <% end %>
              </tr>
            </thead>
            <tbody>
              <%= for recurso <- @recursos do %>
                <tr class="border-b hover:bg-gray-100 transition">
                  <td class="p-3 font-medium"><%= recurso.title %></td>
                  <td class="p-3 font-medium"><%= recurso.category.nome %></td>
                  <td class="p-3 font-medium">
                    <%= for year <- recurso.individuos do %>
                      <span><%= year.nome %></span><%= unless year == List.last(recurso.individuos), do: ", " %>
                    <% end %>
                  </td>
                  <td class="p-3 flex justify-center gap-3">
                    <%= if @current_role == :admin || @resources_filter do %>
                      <!-- Botão Edit (usar link de navegação ou button + phx-click) -->
                      <.link
                        href={~p"/admin/resources/#{recurso.id}/edit"}
                        class="inline-flex items-center hover:bg-[rgb(24,121,59)] text-white px-3 py-1 rounded shadow-sm transition-opacity duration-150 focus:outline-none focus:ring-2 focus:ring-offset-1 focus:ring-[rgb(31,145,73)]"
                        style="background-color: #1F9149;"
                      >
                        <Heroicons.pencil_square mini class="w-4 h-4 mr-1 text-white" />
                        Edit
                      </.link>

                      <!-- Botão Remove -->
                      <button
                        phx-click="ask_delete"
                        phx-value-id={recurso.id}
                        class="inline-flex items-center hover:bg-[rgb(183,28,28)] text-white px-3 py-1 rounded"
                        style="background-color: rgb(217,45,32)"
                      >
                        <Heroicons.trash mini class="w-4 h-4 mr-1 text-white" />
                        <span>Remove</span>
                      </button>
                    <% end %>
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
                Delete Learniing Resource?
              </h3>
              <p class="mt-1 text-base text-gray-500">
                Are you sure you want to delete the Learning Resource
                <b><%= @confirm_delete_resource.title %></b>?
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
    <%= if @load_onto_layer do %>
      <!-- Background -->
      <div class="fixed inset-0 z-40 bg-black/50 pointer-events-none"></div>

      <!-- Modal -->
      <div class="fixed inset-0 z-50 flex items-center justify-center pointer-events-auto">
        <div class="relative bg-white w-full max-w-3xl rounded-2xl shadow-2xl p-6">

          <!-- Close -->
          <button
            phx-click="cancel_load"
            class="absolute top-4 right-4 text-gray-400 hover:text-gray-600"
          >
            ✕
          </button>

          <!-- Header -->
          <h3 class="text-lg font-semibold text-gray-900 mb-4">
            Load Ontology Layer
          </h3>

          <!-- FORM -->
          <form
            phx-submit="ontology_file"
            phx-change="validate_upload"
            class="grid grid-cols-2 gap-4 items-end"
          >
            <div class="flex flex-col gap-1">
              <label class="text-sm font-medium text-gray-700">
                Ontology File
              </label>
              <div id="file" >
                <.live_file_input upload={@uploads.file} />
              </div>

              <%= for entry <- @uploads.file.entries do %>
                <p class="text-sm text-gray-600 mt-1">
                  Selected: <%= entry.client_name %>
                </p>
              <% end %>
            </div>

            <div class="flex flex-col gap-1">
              <label class="text-sm font-medium text-gray-700">
                Layer
              </label>
              <select name="camada" class="rounded-md border px-2 py-2 text-sm">
                <%= for camada <- 1..4 do %>
                  <option value={camada} selected={to_string(camada) == @selected_camada}>
                    <%= camada %>
                  </option>
                <% end %>
              </select>
            </div>

            <!-- BUTTONS -->
            <div class="col-span-4 flex justify-end gap-3 mt-4">
              <button
                type="button"
                phx-click="cancel_load"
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
