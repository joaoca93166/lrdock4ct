defmodule Lrdock4ctWeb.AdminDashboards.AdminTriplesLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  def mount(_params, _session, socket) do
    page = 1
    per_page = 10

    {triplos, total_pages} =
      Ontology.list_triplo_paginated(page, per_page)
    relacoes = Ontology.list_relacao()
    conceitos = Ontology.list_concepts()

    {:ok,
      assign(socket,
        triplos: triplos,
        relacoes: relacoes,
        conceitos: conceitos,
        page: page,
        per_page: per_page,
        total_pages: total_pages,
        adding: false,
        confirm_delete_id: nil,
        username: "Admin")}
  end

  defp reload_page(socket) do
    {triplos, total_pages} =
      Ontology.list_triplo_paginated(
        socket.assigns.page,
        socket.assigns.per_page
      )

    assign(socket, triplos: triplos, total_pages: total_pages)
  end

  def handle_event("change_page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {triplos, total_pages} =
      Ontology.list_triplo_paginated(page, socket.assigns.per_page)

    {:noreply,
    assign(socket,
      triplos: triplos,
      page: page,
      total_pages: total_pages
    )}
  end


  def handle_event("show_add", _, socket) do
    {:noreply, assign(socket, :adding, true)}
  end

  def handle_event("cancel_add", _, socket) do
    {:noreply, assign(socket, :adding, false)}
  end

  def handle_event("save_triplo", %{"sujeito" => sujeito, "relacao" => relacao, "objeto" => objeto, "camada" => camada}, socket) do
    #IO.inspect(%{nome: nome}, label: "📌 RECEBIDO")
    case Ontology.create_triplo(%{
      "sujeito_id" => sujeito,
      "relacao_id" => relacao,
      "objeto_id" => objeto,
      "camada" => camada
    }) do
      {:ok, _} ->
        {:noreply,
        socket
        |> reload_page()
        |> assign(:adding, false)
        |> put_flash(:info, "Triplo adicionado com sucesso!")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Erro: Nome já existe ou é inválido")}
    end
  end

   def handle_event("ask_delete", %{"id" => id}, socket) do
    {:noreply, assign(socket, confirm_delete_id: id)}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    triplo = Ontology.get_triplo(id)
    {:ok, _} = Ontology.delete_triplo(triplo)

    {:noreply,
    socket
    |> assign(confirm_delete_id: nil)
    |> reload_page()}
  end

  def handle_event("cancel_delete", _, socket) do
    {:noreply, assign(socket, confirm_delete_id: nil)}
  end

  def render(assigns) do
    ~H"""
    <div class="flex h-screen">
      <aside class="bg-[#14264B] text-white w-64 flex flex-col items-start px-4 py-6">
        <div class="text-2xl font-bold mb-6">Logo</div>
        <nav class="space-y-4">
          <.link navigate={~p"/admin/dashboard"} class="flex items-center space-x-2 hover:underline"><Heroicons.pencil class="w-5 y-5"/><span>Resources</span></.link>
          <.link navigate={~p"/admin/dashboard/categories"} class="flex items-center space-x-2 hover:underline"><Heroicons.star class="w-5 y-5"/><span>Categories</span></.link>
          <.link navigate={~p"/admin/dashboard/courses"} class="flex items-center space-x-2 hover:underline"><Heroicons.book_open class="w-5 y-5"/><span>Courses</span></.link>
          <.link navigate={~p"/admin/dashboard/scholaryears"} class="flex items-center space-x-2 hover:underline"><Heroicons.calendar class="w-5 y-5"/><span>Scholar Years</span></.link>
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
            <h2 class="text-lg font-semibold">Triples</h2>
            <div class="flex items-center space-x-6">
              <button class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition">
                <Heroicons.bars_3 mini class="w-5 h-5" />
                <span>Filter</span>
              </button>
              <button phx-click="show_add" class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">
                <Heroicons.plus_circle mini class="w-5 h-5" />
                <span>Add Triple</span>
              </button>
            </div>
          </div>
          <table class="w-full  bg-white table-auto text-left">
            <thead style="background-color: #dbe1f5;">
              <tr>
                <th class="p-3">Subject</th>
                <th class="p-3">Relation</th>
                <th class="p-3">Object</th>
                <th class="p-3">Actions</th>
              </tr>
            </thead>
            <%= if @adding do %>
              <tr class="bg-gray-100">
                <td colspan="3" class="p-3">
                  <form phx-submit="save_triplo" class="flex justify-between items-center gap-3">
                    <div id="dropdown-sujeito" phx-update="ignore">
                      <div
                        x-data="{
                          open: false,
                          selectedId: null,
                          selectedLabel: 'Select subject'
                        }"
                        class="relative"
                      >
                        <label class="block text-sm font-medium mb-1">Subject</label>

                        <button
                          type="button"
                          @click="open = !open"
                          class="w-full border rounded px-3 py-2 bg-white text-left"
                        >
                          <span x-text="selectedLabel"></span>
                        </button>

                        <input type="hidden" name="sujeito" x-ref="hidden" />

                        <div
                          x-show="open"
                          x-cloak
                          @click.outside="open = false"
                          class="absolute z-10 mt-1 w-full bg-white border rounded shadow max-h-48 overflow-auto"
                        >
                          <%= for c <- @conceitos do %>
                            <div
                              data-id={c.id}
                              data-label={c.nome}
                              @click="
                                selectedId = $el.dataset.id;
                                selectedLabel = $el.dataset.label;
                                $refs.hidden.value = selectedId;
                                open = false
                              "
                              class="px-3 py-2 hover:bg-gray-100 cursor-pointer"
                            >
                              <%= c.nome %>
                            </div>
                          <% end %>
                        </div>
                      </div>
                    </div>
                    <div id="dropdown-relacao" phx-update="ignore">
                      <div
                        x-data="{
                          open: false,
                          selectedId: null,
                          selectedLabel: 'Select relation'
                        }"
                        class="relative"
                      >
                        <label class="block text-sm font-medium mb-1">Relation</label>

                        <button
                          type="button"
                          @click="open = !open"
                          class="w-full border rounded px-3 py-2 bg-white text-left"
                        >
                          <span x-text="selectedLabel"></span>
                        </button>

                        <input type="hidden" name="relacao" x-ref="hidden" />

                        <div
                          x-show="open"
                          x-cloak
                          @click.outside="open = false"
                          class="absolute z-10 mt-1 w-full bg-white border rounded shadow max-h-48 overflow-auto"
                        >
                          <%= for r <- @relacoes do %>
                            <div
                              data-id={r.id}
                              data-label={r.nome}
                              @click="
                                selectedId = $el.dataset.id;
                                selectedLabel = $el.dataset.label;
                                $refs.hidden.value = selectedId;
                                open = false
                              "
                              class="px-3 py-2 hover:bg-gray-100 cursor-pointer"
                            >
                              <%= r.nome %>
                            </div>
                          <% end %>
                        </div>
                      </div>
                    </div>
                    <div id="dropdown-objeto" phx-update="ignore">
                      <div
                        x-data="{
                          open: false,
                          selectedId: null,
                          selectedLabel: 'Select object'
                        }"
                        class="relative"
                      >
                        <label class="block text-sm font-medium mb-1">Subject</label>

                        <button
                          type="button"
                          @click="open = !open"
                          class="w-full border rounded px-3 py-2 bg-white text-left"
                        >
                          <span x-text="selectedLabel"></span>
                        </button>

                        <input type="hidden" name="objeto" x-ref="hidden" />

                        <div
                          x-show="open"
                          x-cloak
                          @click.outside="open = false"
                          class="absolute z-10 mt-1 w-full bg-white border rounded shadow max-h-48 overflow-auto"
                        >
                          <%= for c <- @conceitos do %>
                            <div
                              data-id={c.id}
                              data-label={c.nome}
                              @click="
                                selectedId = $el.dataset.id;
                                selectedLabel = $el.dataset.label;
                                $refs.hidden.value = selectedId;
                                open = false
                              "
                              class="px-3 py-2 hover:bg-gray-100 cursor-pointer"
                            >
                              <%= c.nome %>
                            </div>
                          <% end %>
                        </div>
                      </div>
                    </div>
                    <select name="camada" id="camada" class="rounded-md border border-gray-300 shadow-s pl-2 pr-8 h-8 w-24 gap-2 text-sm bg-white">
                      <%= for camada <- 1..4 do %>
                        <option value={camada}><%= camada %></option>
                      <% end %>
                    </select>

                    <button type="submit" class="bg-green-700 hover:bg-green-800 text-white px-3 py-1 rounded">
                      Guardar
                    </button>

                    <button type="button" phx-click="cancel_add" class="text-gray-600">
                      Cancelar
                    </button>
                  </form>
                </td>
              </tr>
            <% end %>
            <tbody>
              <%= for triplo <- @triplos do %>
                <tr class="border-b hover:bg-gray-100 transition">
                  <td class="p-3 font-medium"><%= triplo.subject %></td>
                  <td class="p-3 font-medium"><%= triplo.relation %></td>
                  <td class="p-3 font-medium"><%= triplo.object %></td>
                  <td class="p-3 flex justify-center gap-3">
                    <!-- Botão Edit (usar link de navegação ou button + phx-click) -->
                    <.link
                      navigate={"#"}
                      class="inline-flex items-center hover:bg-[rgb(24,121,59)] text-white px-3 py-1 rounded shadow-sm transition-opacity duration-150 focus:outline-none focus:ring-2 focus:ring-offset-1 focus:ring-[rgb(31,145,73)]"
                      style="background-color: #1F9149;"
                    >
                      <!-- Assegura que o SVG usa a cor de texto -->
                      <Heroicons.pencil_square mini class="w-4 h-4 mr-1 text-white" />
                      <span>Edit</span>
                    </.link>

                    <!-- Botão Remove -->
                    <button
                      phx-click="ask_delete"
                      phx-value-id={triplo.id}
                      class="inline-flex items-center hover:bg-[rgb(183,28,28)] text-white px-3 py-1 rounded"
                      style="background-color: rgb(217,45,32)"
                    >
                      <Heroicons.trash mini class="w-4 h-4 mr-1 text-white" />
                      <span>Remove</span>
                    </button>
                  </td>
                </tr>
              <% end %>
            </tbody>
          </table>~
          <div class="flex justify-between items-center px-4 py-3 bg-white border-t">
            <button
              phx-click="change_page"
              phx-value-page={@page - 1}
              disabled={@page == 1}
              class="px-3 py-1 rounded bg-gray-200 disabled:opacity-50"
            >
              Anterior
            </button>

            <span class="text-sm text-gray-600">
              Página <%= @page %> de <%= @total_pages %>
            </span>

            <button
              phx-click="change_page"
              phx-value-page={@page + 1}
              disabled={@page >= @total_pages}
              class="px-3 py-1 rounded bg-gray-200 disabled:opacity-50"
            >
              Seguinte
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
                Delete Triple?
              </h3>
              <p class="mt-1 text-sm text-gray-500">
                Are you sure you want to delete this Triple?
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
    """
  end
end
