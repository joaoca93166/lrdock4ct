defmodule Lrdock4ctWeb.AdminDashboards.AdminRelationsLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  def mount(_params, _session, socket) do
    page = 1
    per_page = 10

    {relacoes, total_pages} =
      Ontology.list_relacao_paginated(page, per_page)

    {:ok,
     assign(socket,
       relacoes: relacoes,
       page: page,
       per_page: per_page,
       total_pages: total_pages,
       editing_id: nil,
       edited_nome: nil,
       adding: false,
       confirm_delete_id: nil,
       username: "Admin"
     )}
  end

  defp reload_page(socket) do
    {relacoes, total_pages} =
      Ontology.list_relacao_paginated(
        socket.assigns.page,
        socket.assigns.per_page
      )

    assign(socket, relacoes: relacoes, total_pages: total_pages)
  end

  def handle_event("change_page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {relacoes, total_pages} =
      Ontology.list_relacao_paginated(page, socket.assigns.per_page)

    {:noreply,
    assign(socket,
      relacoes: relacoes,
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

  def handle_event("save_relacao", %{"nome" => nome, "camada" => camada}, socket) do
    IO.inspect(%{nome: nome}, label: "📌 RECEBIDO")
    case Ontology.create_relacao(%{"nome" => nome, "camada" => camada}) do
      {:ok, _} ->
        {:noreply,
        socket
        |> reload_page()
        |> assign(:adding, false)
        |> put_flash(:info, "Relação adicionada com sucesso!")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Erro: Nome já existe ou é inválido")}
    end
  end

  # edit relacao
  def handle_event("edit", %{"id" => id}, socket) do
    relacao = Enum.find(socket.assigns.relacoes, &("#{&1.id}" == id))
    {:noreply, assign(socket, editing_id: relacao.id, edited_nome: relacao.nome)}
  end

  # Cancelar edição
  def handle_event("cancel_edit", _, socket) do
    {:noreply, assign(socket, editing_id: nil, edited_nome: nil)}
  end

  # Guardar eedição
  def handle_event("save_edit", %{"_id" => id, "nome" => nome}, socket) do
    IO.inspect(%{id: id, nome: nome}, label: "🟢 save_edit params")

    relacao = Ontology.get_relacao(id)

    case Ontology.update_relacao(relacao, %{nome: nome}) do
      {:ok, _} ->
        {:noreply,
         socket
         |> reload_page()
         |> assign(:editing_id, nil)
         |> assign(:edited_nome, nil)
         |> put_flash(:info, "Relação atualizada com sucesso!")}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Erro ao atualizar relação.")}
    end
  end

  def handle_event("update_nome", %{"nome" => nome}, socket) do
    {:noreply, assign(socket, :edited_nome, nome)}
  end

  def handle_event("ask_delete", %{"id" => id}, socket) do
    {:noreply, assign(socket, confirm_delete_id: id)}
  end

  # Apagar relação
  def handle_event("delete", %{"id" => id}, socket) do
    relacao = Ontology.get_relacao(id)
    {:ok, _} = Ontology.delete_relacao(relacao)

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
      <!-- Sidebar -->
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

      <!-- Main content -->
      <main class="flex-1 bg-[#ECEFF9] p-10 overflow-y-auto">
        <div class="overflow-x-auto shadow rounded-b">
          <!-- Header -->
          <div style="background-color: #657094;" class="text-white px-6 py-4 flex justify-between items-center rounded-t-md shadow">
            <!-- Título -->
            <h2 class="text-lg font-semibold">Relations</h2>
            <div class="flex items-center space-x-6">
              <button class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition">
                <Heroicons.bars_3 mini class="w-5 h-5" />
                <span>Filter</span>
              </button>
              <button phx-click="show_add" class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">
                <Heroicons.plus_circle mini class="w-5 h-5" />
                <span>Add Relation</span>
              </button>
            </div>
          </div>

          <!-- Table -->
          <table class="w-full bg-white table-auto text-left">
            <thead style="background-color: #dbe1f5;">
              <tr class="text-gray-700">
                <th class="p-3">Relation</th>
                <th class="p-3">Layer</th>
                <th class="p-3 text-center">Actions</th>
              </tr>
            </thead>
            <%= if @adding do %>
              <tr class="bg-gray-100">
                <td colspan="3" class="p-3">
                  <form phx-submit="save_relacao" class="flex justify-between items-center gap-3">
                    <input
                      type="text"
                      name="nome"
                      placeholder="Relation..."
                      class="border rounded px-2 py-1 flex-1"
                      required
                    />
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
              <%= for relacao <- @relacoes do %>
                <tr class="border-b hover:bg-gray-100 transition">
                  <%= if @editing_id == relacao.id do %>
                    <td colspan="2" class="p-3">
                      <form phx-submit="save_edit" phx-change="update_nome" class="flex justify-between items-center gap-3">
                        <input type="hidden" name="_id" value={relacao.id} />
                        <input
                          type="text"
                          name="nome"
                          value={@edited_nome || relacao.nome}
                          class="border rounded px-2 py-1 flex-1"
                          phx-debounce="300"
                        />
                        <div class="p-3 font-medium"><%= relacao.camada %></div>
                        <div class="flex gap-2">
                          <button type="submit" class="bg-green-700 hover:bg-green-800 text-white px-3 py-1 rounded">
                            Save
                          </button>
                          <button type="button" phx-click="cancel_edit" class="text-gray-600">
                            Cancel
                          </button>
                        </div>
                      </form>
                    </td>
                  <% else %>
                    <td class="p-3 font-medium"><%= relacao.nome %></td>
                    <td class="p-3 font-medium"><%= relacao.camada %></td>
                    <td class="p-3 flex justify-center gap-3">
                      <button
                        phx-click="edit"
                        phx-value-id={relacao.id}
                        class="inline-flex items-center hover:bg-[rgb(24,121,59)] text-white px-3 py-1 rounded shadow-sm transition-opacity duration-150 focus:outline-none focus:ring-2 focus:ring-offset-1 focus:ring-[rgb(31,145,73)]"
                        style="background-color: #1F9149;"
                      >
                        <Heroicons.pencil_square mini class="w-4 h-4 mr-1 text-white" />
                        Edit
                      </button>
                      <button
                        phx-click="ask_delete"
                        phx-value-id={relacao.id}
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
                Delete Relation?
              </h3>
              <p class="mt-1 text-sm text-gray-500">
                Are you sure you want to delete this Relation?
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
