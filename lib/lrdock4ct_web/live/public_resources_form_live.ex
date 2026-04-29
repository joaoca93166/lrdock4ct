defmodule Lrdock4ctWeb.PublicResourcesFormLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology


  # CARREGAR TRIPLOS DA CAMADA 2 E 4
  def mount(params, session, socket) do
    admin_name = Map.get(session, "admin_username")
    linguagens = Ontology.list_linguagem()
    disciplinas = Ontology.list_disciplina()
    anos = Ontology.list_individuos()
    categorias = Ontology.list_categoria()
    concepts = Ontology.list_concepts()

    socket =
     socket
     |> assign(:admin_name, admin_name)
     |> assign(:linguagens, linguagens)
     |> assign(:disciplinas, disciplinas)
     |> assign(:anos, anos)
     |> assign(:categorias, categorias)
     |> assign(:conceitos, concepts)
     |> assign(:subjects_names, nil)
     |> assign(:languages_names, nil)
     |> assign(:years_names, nil)
     |> assign(:concepts_names, nil)
     |> assign(:guidelines_names, nil)
     |> assign(:form_params, nil)
     |> assign(:show_flash_model, nil )
     |> assign(:page_title, "New Learning Resource")
     |> allow_upload(:files,
        accept: ~w(.pdf .doc .docx .png .jpg .zip),
        max_entries: 10,
        auto_upload: true
      )
     |> allow_upload(:cover_image,
        accept: ~w(.jpg .jpeg .png),
        max_entries: 1,
        auto_upload: true
      )

     case params do
      %{"id" => id} ->
        recurso = Ontology.get_recurso!(id)
        changeset = Ontology.Recurso.changeset(recurso, %{})

        socket =
          socket
          |> assign(:recurso, recurso)
          |> assign(:subjects_ids, Enum.map(recurso.subjects, & &1.id))
          |> assign(:languages_ids, Enum.map(recurso.languages, & &1.id))
          |> assign(:years_ids, Enum.map(recurso.individuos, & &1.id))
          |> assign(:concepts_ids, Enum.map(recurso.concepts, & &1.id))
          |> assign(:guidelines_ids, Enum.map(recurso.guidelines, & &1.id))
          |> assign(:subjects_names, Enum.map(recurso.subjects, & &1.nome))
          |> assign(:languages_names, Enum.map(recurso.languages, & &1.nome))
          |> assign(:years_names, Enum.map(recurso.individuos, & &1.nome))
          |> assign(:concepts_names, Enum.map(recurso.concepts, & &1.nome))
          |> assign(:guidelines_names, Enum.map(recurso.guidelines, & &1.nome))
          |> assign(:page_title, "Edit Learning Resource")
          |> assign(:mode, :edit)
          |> assign(:changeset, changeset)

        {:ok, socket}

      _ ->
        recurso = %Ontology.Recurso{}
        changeset = Ontology.Recurso.changeset(recurso, %{})
        socket =
          socket
          |> assign(:recurso, nil)
          |> assign(:page_title, "New Learning Resource")
          |> assign(:mode, :new)
          |> assign(:changeset, changeset)

        {:ok, socket}
    end
  end

  def handle_event("validate", %{"recurso" => params}, socket) do
    params =
      params
      |> convert_to_integer("min_age")
      |> convert_to_integer("max_age")
      |> convert_to_integer("category_id")
      |> convert_id_lists(["concepts", "subjects", "languages", "years", "guidelines"])

    changeset =
      socket.assigns.recurso
      |> Lrdock4ct.Ontology.change_recurso(params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :changeset, changeset)}
  end

  def handle_event("validate", _params, socket) do
    {:noreply, socket}
  end

  def handle_event("noop", params, socket) do
    {:noreply, assign(socket, :form_params, params)}
  end


  def handle_event("save", params, socket) do
    # Converte strings de inteiros
    params =
      params
      |> convert_to_integer("min_age")
      |> convert_to_integer("max_age")
      |> convert_to_integer("category_id")
      |> convert_id_lists(["concepts", "subjects", "languages", "years", "guidelines"])

    uploaded_files =
      consume_uploaded_entries(socket, :files, fn %{path: path}, entry ->
        dest =
          Path.join([
            :code.priv_dir(:lrdock4ct),
            "static/uploads",
            entry.client_name
          ])

        File.cp!(path, dest)
        {:ok, "/uploads/" <> entry.client_name}
      end)

    {completed, _in_progress} = uploaded_entries(socket, :cover_image)

    cover_image =
      case completed do
        [] ->
          nil

        _ ->
          consume_uploaded_entries(socket, :cover_image, fn %{path: path}, entry ->
            dest =
              Path.join([
                :code.priv_dir(:lrdock4ct),
                "static/uploads",
                entry.client_name
              ])

            File.cp!(path, dest)
            {:ok, "/uploads/" <> entry.client_name}
          end)
          |> List.first()
      end

    params =
      params
      |> Map.put("file_paths", uploaded_files)
      |> Map.put("cover_image_path", cover_image)

    case socket.assigns.mode do
      :new ->
        case Lrdock4ct.Ontology.create_recurso(params) do
          {:ok, _recurso} ->
            {:noreply,
            socket
            |> put_flash(:info, "Resource created successfully")
            |> assign(:show_flash_model, "ok" )}
            #|> push_navigate(to: "/resources")
          {:error, %Ecto.Changeset{} = changeset} ->

            {:noreply,
            socket
            |> put_flash(:info, "Error creating resource")
            |> assign(:changeset, changeset)
            |> assign(:show_flash_model, "er" )}
        end
      :edit ->
        recurso = socket.assigns.recurso

        existing_files = recurso.file_paths || []

        all_files =
          case uploaded_files do
            [] -> existing_files
            new -> existing_files ++ new
          end

        params =
          params
          |> Map.put("file_paths", all_files)
          |> Map.update("cover_image_path", recurso.cover_image_path, fn
            nil -> recurso.cover_image_path
            new -> new
          end)

        case Ontology.update_recurso(recurso, params) do
          {:ok, _} ->
            {:noreply,
            socket
            |> put_flash(:info, "Resource updated successfully")
            |> assign(:show_flash_model, "ok" )}

          {:error, changeset} ->
            {:noreply,
            socket
            |> put_flash(:info, "Error updating resource")
            |> assign(:changeset, changeset)
            |> assign(:show_flash_model, "er" )}
        end
    end
  end

  def handle_event("confirm_flash_model", _, socket) do
    {:noreply,
    socket
    |> assign(:show_flash_mode, nil)
    |> push_navigate(to: "/resources")}
  end

  def handle_event("close_flash_model", _, socket) do
    {:noreply, assign(socket, show_flash_model: nil)}
  end

  # Função auxiliar para converter strings para inteiros
  defp convert_to_integer(params, key) do
    case Map.get(params, key) do
      nil -> params
      "" -> Map.put(params, key, nil)
      value -> Map.put(params, key, String.to_integer(value))
    end
  end

  # Função auxiliar para converter listas de strings para listas de inteiros
  defp convert_id_lists(params, keys) do
    Enum.reduce(keys, params, fn key, acc ->
      case Map.get(acc, key) do
        nil -> Map.put(acc, key, [])  # Se não houver seleção, retorna lista vazia
        list when is_list(list) -> Map.put(acc, key, Enum.map(list, &String.to_integer/1))
        value -> Map.put(acc, key, [String.to_integer(value)])
      end
    end)
  end



  def render(assigns) do
    ~H"""
    <style>
      [x-cloak] { display: none !important; }
    </style>



    <div class="min-h-screen bg-[#f4f5fb]">
      <main class="p-8">
        <div style="background-color:rgb(255, 255, 255);" class="space-y-6 text-black justify-center px-6 py-10 items-center rounded-t-md shadow">
          <div>
            <h1 class="text-3xl font-bold text-center">New Learning Resource</h1>
          </div>
          <div>
            <p class="text-center mt-2">Please provide us with all the information needed about the resource you want to add</p>
          </div>

        </div>

        <!-- Placeholder image -->
        <div class="mt-4 flex justify-center">
          <div class="w-[80%] h-64 bg-gray-300 flex items-center justify-center">
            <svg xmlns="http://www.w3.org/2000/svg" class="h-16 w-16 text-gray-500" viewBox="0 0 24 24" fill="currentColor">
              <path d="M12 5a7 7 0 1 1 0 14a7 7 0 0 1 0-14Zm0-3a10 10 0 1 0 0 20a10 10 0 0 0 0-20Zm1 10.586L16.95 8.636l1.414 1.414L13 15.414l-4.95-4.95L9.464 9.05L13 12.586Z"/>
            </svg>
          </div>
        </div>

        <!-- Form ADICIONAR MARGEM -->
        <.form for={%{}} phx-submit="save" phx-change="noop" enctype="multipart/form-data" class="bg-[#f4f5fb]">
          <table class="table-auto w-full border border-gray-300 text-sm">
            <tbody>
              <tr>
                <td class="p-2 font-semibold">Title</td>
                <td class="p-2">
                  <input type="text" name="title" value={@form_params["title"] || (@recurso && @recurso.title) || ""} class="w-full border rounded px-2 py-1" />
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Cover image</td>
                <td class="p-2">
                  <div id="upload_cover" >
                    <.live_file_input upload={@uploads.cover_image} />
                  </div>

                  <%= for entry <- @uploads.cover_image.entries do %>
                    <p class="text-sm text-gray-600 mt-1">
                      Selected: <%= entry.client_name %>
                    </p>
                  <% end %>

                  <%= if @recurso && @recurso.cover_image_path do %>
                    <p class="text-sm mt-2">
                      Current image: <%= Path.basename(@recurso.cover_image_path) %>
                    </p>
                  <% end %>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Learning Objective</td>
                <td class="p-2">
                  <textarea type="text" name="objective" class="w-full border rounded px-2 py-1"><%= @form_params["objective"] || (@recurso && @recurso.objective) || "" %></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Description</td>
                <td class="p-2">
                  <textarea type="text" name="description" class="w-full border rounded px-2 py-1" ><%= @form_params["description"] || (@recurso && @recurso.description) || "" %></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Category</td>
                <td class="p-2">
                  <div id="dropdown-category" phx-update="ignore">
                    <div
                      x-data={"{
                        open: false,
                        search: '',
                        selected: #{Jason.encode!(@recurso && @recurso.category.nome || "")},
                        select(value) {
                          this.selected = value
                          this.open = false
                        },
                        label() {
                          return this.selected || 'Select Category'
                        },
                        matches(el) {
                          return el.textContent
                            .toLowerCase()
                            .includes(this.search.toLowerCase())
                        }
                      }"}
                      class="relative w-72"
                    >
                      <!-- INPUT PRINCIPAL -->
                      <input
                        type="text"
                        readonly
                        @click="open = true"
                        x-bind:value="label()"
                        class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                      />

                      <!-- OVERLAY (ATRÁS DO DROPDOWN) -->
                      <div
                        x-show="open"
                        x-cloak
                        @click="open = false"
                        class="fixed inset-0 z-0"
                      ></div>

                      <!-- DROPDOWN -->
                      <div
                        x-show="open"
                        @click.outside="open = false"
                        x-cloak
                        class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                      >
                        <!-- PESQUISA -->
                        <input
                          type="text"
                          placeholder="Search Category..."
                          x-model="search"
                          class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                        />

                        <!-- LISTA -->
                        <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">
                          <%= for categoria <- @categorias do %>
                            <label
                              x-show="matches($el)"
                              class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                            >
                              <input
                                type="radio"
                                name="category_id"
                                value={categoria.id}
                                checked={if @recurso, do: categoria.id == @recurso.category.id}
                                @change={"select('#{categoria.nome}')"}
                                class="border-gray-300"
                              />
                              <span><%= categoria.nome %></span>
                            </label>
                          <% end %>
                        </div>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Type</td>
                <td class="p-2">
                  <div id="dropdown-type"

                    x-data={"{
                      open: false,
                      selected: #{Jason.encode!(@recurso && @recurso.type || "")} }"}
                    phx-update="ignore" class="relative inline-block text-left">
                    <!-- Botão -->
                    <button @click="open = !open"
                            type="button"
                            class="inline-flex justify-between w-48 rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
                      <span x-text="selected || 'Select Type'"></span>
                      <svg class="-mr-1 ml-2 h-5 w-5" fill="currentColor" viewBox="0 0 20 20">
                        <path fill-rule="evenodd" d="M5.23 7.21a.75.75 0 011.06.02L10 11.293l3.71-4.063a.75.75 0 011.08 1.04l-4.25 4.667a.75.75 0 01-1.08 0L5.21 8.27a.75.75 0 01.02-1.06z" clip-rule="evenodd" />
                      </svg>
                    </button>

                    <!-- Dropdown -->
                    <div x-show="open"
                        x-cloak
                        @click.outside="open = false"
                        x-transition
                        class="mt-2 w-48 bg-white border rounded border-black shadow z-10">
                      <div class="p-2 space-y-2 text-sm">
                        <label class="flex items-center space-x-2">
                          <input type="radio" name="type" value="Plugged" checked={if @recurso, do: @recurso.type == "Plugged"} @change="selected = 'Plugged'; open = false" />
                          <span>Plugged</span>
                        </label>
                        <label class="flex items-center space-x-2">
                          <input type="radio" name="type" value="Unplugged" checked={if @recurso, do: @recurso.type == "Unplugged"} @change="selected = 'Unplugged'; open = false" />
                          <span>Unplugged</span>
                        </label>
                        <label class="flex items-center space-x-2">
                          <input type="radio" name="type" value="Both" checked={if @recurso, do: @recurso.type == "Both"} @change="selected = 'Both'; open = false" />
                          <span>Both</span>
                        </label>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Materials</td>
                <td class="p-2">
                  <textarea type="text" name="materials" class="w-full border rounded px-2 py-1"><%=@form_params["materials"] || (@recurso && @recurso.materials) || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Subjects</td>
                <td class="p-2">
                  <div id="dropdown-subjects" phx-update="ignore">
                    <div
                      x-data={"{
                        open: false,
                        search: '',
                        selected: #{Jason.encode!(@subjects_names || [])},
                        toggle(value) {
                          if (this.selected.includes(value)) {
                            this.selected = this.selected.filter(v => v !== value)
                          } else {
                            this.selected.push(value)
                          }
                        },
                        label() {
                          return this.selected.length
                            ? this.selected.join(', ')
                            : 'Select subjects'
                        },
                        matches(el) {
                          return el.textContent
                            .toLowerCase()
                            .includes(this.search.toLowerCase())
                        }
                      }"}
                      class="relative w-72"
                    >
                      <!-- INPUT PRINCIPAL -->
                      <input
                        type="text"
                        readonly
                        @click="open = true"
                        x-bind:value="label()"
                        class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                      />

                      <!-- OVERLAY (ATRÁS DO DROPDOWN) -->
                      <div
                        x-show="open"
                        x-cloak
                        @click="open = false"
                        class="fixed inset-0 z-0"
                      ></div>

                      <!-- DROPDOWN -->
                      <div
                        x-show="open"
                        @click.outside="open = false"
                        x-cloak
                        class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                      >
                        <!-- PESQUISA -->
                        <input
                          type="text"
                          placeholder="Search subjects..."
                          x-model="search"
                          class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                        />

                        <!-- LISTA -->
                        <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">
                          <%= for disciplina <- @disciplinas do %>
                            <label
                              x-show="matches($el)"
                              class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                            >
                              <input
                                type="checkbox"
                                name="subjects[]"
                                value={disciplina.id}
                                checked={if @recurso, do: disciplina.id in (@subjects_ids || [])}
                                @change={"toggle('#{disciplina.nome}')"}
                                class="rounded border-gray-300"
                              />
                              <span><%= disciplina.nome %></span>
                            </label>
                          <% end %>
                        </div>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>
              <tr>
                <td class="p-2 font-semibold">Languages</td>
                <td class="p-2">
                  <div id="dropdown-language" phx-update="ignore">
                    <div
                      x-data={"{
                        open: false,
                        search: '',
                        selected: #{Jason.encode!(@languages_names || [])},
                        toggle(value) {
                          if (this.selected.includes(value)) {
                            this.selected = this.selected.filter(v => v !== value)
                          } else {
                            this.selected.push(value)
                          }
                        },
                        label() {
                          return this.selected.length
                            ? this.selected.join(', ')
                            : 'Select Languages'
                        },
                        matches(el) {
                          return el.textContent
                            .toLowerCase()
                            .includes(this.search.toLowerCase())
                        }
                      }"}
                      class="relative w-72"
                    >
                      <!-- INPUT PRINCIPAL -->
                      <input
                        type="text"
                        readonly
                        @click="open = true"
                        x-bind:value="label()"
                        class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                      />

                      <!-- OVERLAY (ATRÁS DO DROPDOWN) -->
                      <div
                        x-show="open"
                        x-cloak
                        @click="open = false"
                        class="fixed inset-0 z-0"
                      ></div>

                      <!-- DROPDOWN -->
                      <div
                        x-show="open"
                        @click.outside="open = false"
                        x-cloak
                        class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                      >
                        <!-- PESQUISA -->
                        <input
                          type="text"
                          placeholder="Search subjects..."
                          x-model="search"
                          class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                        />

                        <!-- LISTA -->
                        <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">
                          <%= for linguagem <- @linguagens do %>
                            <label
                              x-show="matches($el)"
                              class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                            >
                              <input
                                type="checkbox"
                                name="languages[]"
                                value={linguagem.id}
                                checked={if @recurso, do: linguagem.id in (@languages_ids || [])}
                                @change={"toggle('#{linguagem.nome}')"}
                                class="rounded border-gray-300"
                              />
                              <span><%= linguagem.nome %></span>
                            </label>
                          <% end %>
                        </div>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Scholar Years</td>
                <td class="p-2">
                  <div id="dropdown-years" phx-update="ignore">
                    <div
                      x-data={"{
                        open: false,
                        search: '',
                        selected: #{Jason.encode!(@years_names || [])},
                        toggle(value) {
                          if (this.selected.includes(value)) {
                            this.selected = this.selected.filter(v => v !== value)
                          } else {
                            this.selected.push(value)
                          }
                        },
                        label() {
                          return this.selected.length
                            ? this.selected.join(', ')
                            : 'Select scholar years'
                        },
                        matches(el) {
                          return el.textContent
                            .toLowerCase()
                            .includes(this.search.toLowerCase())
                        }
                      }"}
                      class="relative w-72"
                    >
                      <!-- INPUT PRINCIPAL -->
                      <input
                        type="text"
                        readonly
                        @click="open = true"
                        x-bind:value="label()"
                        class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                      />

                      <!-- OVERLAY (ATRÁS DO DROPDOWN) -->
                      <div
                        x-show="open"
                        x-cloak
                        @click="open = false"
                        class="fixed inset-0 z-0"
                      ></div>

                      <!-- DROPDOWN -->
                      <div
                        x-show="open"
                        @click.outside="open = false"
                        x-cloak
                        class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                      >
                        <!-- PESQUISA -->
                        <input
                          type="text"
                          placeholder="Search subjects..."
                          x-model="search"
                          class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                        />

                        <!-- LISTA -->
                        <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">
                          <%= for ano <- @anos do %>
                            <%= if ano.camada == 3 do %>
                              <label
                                x-show="matches($el)"
                                class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                              >
                                <input
                                  type="checkbox"
                                  name="years[]"
                                  value={ano.id}
                                  checked={if @recurso, do: ano.id in (@years_ids || [])}
                                  @change={"toggle('#{ano.nome}')"}
                                  class="rounded border-gray-300"
                                />
                                <span><%= ano.nome %></span>
                              </label>
                            <% end %>
                          <% end %>
                        </div>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>




              <tr>
                <td class="p-2 font-semibold">Requirements</td>
                <td class="p-2">
                  <textarea type="text" name="requirements" class="w-full border rounded px-2 py-1"><%=@form_params["requirements"] || (@recurso && @recurso.requirements) || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Usage Rules</td>
                <td class="p-2">
                  <textarea type="text" name="usage_rules" class="w-full border rounded px-2 py-4"><%=@form_params["usage_rules"] || (@recurso && @recurso.usage_rules) || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Evaluation Method</td>
                <td class="p-2">
                  <textarea type="text" name="evaluation_method" class="w-full border rounded px-2 py-4"><%=@form_params["evaluation_method"] || (@recurso && @recurso.evaluation_method) || ""%></textarea>
                </td>
              </tr>
              <tr>
                <td class="p-2 font-semibold">Age</td>
                <td class="p-2">
                  <div class="flex gap-6">
                    <div class="flex items-center gap-2">
                      <label for="min_age" class="text-sm font-medium">Mínima</label>
                      <select name="min_age" id="min_age" class="rounded-md border border-gray-300 shadow-s pl-2 pr-8 h-8 w-24 gap-2 text-sm bg-white">
                        <%= for age <- 3..30 do %>
                          <option value={age} selected={if @recurso, do: @recurso && @recurso.min_age == age}><%= age %></option>
                        <% end %>
                      </select>
                    </div>
                    <div class="flex items-center gap-2">
                      <label for="max_age" class="text-sm font-medium">Máxima</label>
                      <select name="max_age" id="max_age" class="rounded-md border border-gray-300 shadow-s pl-2 pr-8 h-8 w-24 gap-2 text-sm bg-white">
                        <option value="">None</option>
                        <%= for age <- 3..30 do %>
                          <option value={age} selected={if @recurso, do: @recurso && @recurso.max_age == age}><%= age %></option>
                        <% end %>
                      </select>
                    </div>
                  </div>
                </td>
              </tr>
              <tr>
                <td class="p-2 font-semibold">Trains</td>
                <td class="p-2">
                  <div id="dropdown-concepts" phx-update="ignore">
                    <div
                      x-data={"{
                        open: false,
                        search: '',
                        selected: #{Jason.encode!(@concepts_names || [])},
                        toggle(value) {
                          if (this.selected.includes(value)) {
                            this.selected = this.selected.filter(v => v !== value)
                          } else {
                            this.selected.push(value)
                          }
                        },
                        label() {
                          return this.selected.length
                            ? this.selected.join(', ')
                            : 'Select concepts'
                        },
                        matches(el) {
                          return el.textContent
                            .toLowerCase()
                            .includes(this.search.toLowerCase())
                        }
                      }"}
                      class="relative w-72"
                    >
                      <!-- INPUT PRINCIPAL -->
                      <input
                        type="text"
                        readonly
                        @click="open = true"
                        x-bind:value="label()"
                        class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                      />

                      <!-- OVERLAY (ATRÁS DO DROPDOWN) -->
                      <div
                        x-show="open"
                        x-cloak
                        @click="open = false"
                        class="fixed inset-0 z-0"
                      ></div>

                      <!-- DROPDOWN -->
                      <div
                        x-show="open"
                        @click.outside="open = false"
                        x-cloak
                        class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                      >
                        <!-- PESQUISA -->
                        <input
                          type="text"
                          placeholder="Search concepts..."
                          x-model="search"
                          class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                        />

                        <!-- LISTA -->
                        <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">
                          <%= for conceito <- @conceitos do %>
                            <label
                              x-show="matches($el)"
                              class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                            >
                              <input
                                type="checkbox"
                                name="concepts[]"
                                value={conceito.id}
                                checked={if @recurso, do: conceito.id in (@concepts_ids || [])}
                                @change={"toggle('#{conceito.nome}')"}
                                class="rounded border-gray-300"
                              />
                              <span><%= conceito.nome %></span>
                            </label>
                          <% end %>
                        </div>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Duration</td>
                <td class="p-2">
                  <textarea type="text" name="duration" class="w-full border rounded px-2 py-1" ><%=@form_params["duration"] || (@recurso && @recurso.duration) || ""%></textarea>
                </td>
              </tr>


              <tr>
                <td class="p-2 font-semibold">Neuroeducation Guidelines</td>
                <td class="p-2">
                  <div id="dropdown-guidelines" phx-update="ignore">
                    <div
                      x-data={"{
                        open: false,
                        search: '',
                        selected: #{Jason.encode!(@guidelines_names || [])},
                        toggle(value) {
                          if (this.selected.includes(value)) {
                            this.selected = this.selected.filter(v => v !== value)
                          } else {
                            this.selected.push(value)
                          }
                        },
                        label() {
                          return this.selected.length
                            ? this.selected.join(', ')
                            : 'Select Guidelines'
                        },
                        matches(el) {
                          return el.textContent
                            .toLowerCase()
                            .includes(this.search.toLowerCase())
                        }
                      }"}
                      class="relative w-72"
                    >
                      <!-- INPUT PRINCIPAL -->
                      <input
                        type="text"
                        readonly
                        @click="open = true"
                        x-bind:value="label()"
                        class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                      />

                      <!-- OVERLAY (ATRÁS DO DROPDOWN) -->
                      <div
                        x-show="open"
                        x-cloak
                        @click="open = false"
                        class="fixed inset-0 z-0"
                      ></div>

                      <!-- DROPDOWN -->
                      <div
                        x-show="open"
                        @click.outside="open = false"
                        x-cloak
                        class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                      >
                        <!-- PESQUISA -->
                        <input
                          type="text"
                          placeholder="Search guidelines..."
                          x-model="search"
                          class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                        />

                        <!-- LISTA -->
                        <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">
                          <%= for conceito <- @conceitos do %>
                            <%= if conceito.camada == 4 do %>
                              <label
                                x-show="matches($el)"
                                class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                              >
                                <input
                                  type="checkbox"
                                  name="guidelines[]"
                                  value={conceito.id}
                                  checked={if @recurso, do: conceito.id in (@guidelines_ids || [])}
                                  @change={"toggle('#{conceito.nome}')"}
                                  class="rounded border-gray-300"
                                />
                                <span><%= conceito.nome %></span>
                              </label>
                            <% end %>
                          <% end %>
                        </div>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Author</td>
                <td class="p-2">
                  <textarea type="text" name="author" class="w-full border rounded px-2 py-1"><%=@form_params["author"] || (@recurso && @recurso.author) || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Link</td>
                <td class="p-2">
                  <textarea type="text" name="link" class="w-full border rounded px-2 py-1"><%=@form_params["link"] || (@recurso && @recurso.link) || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Files</td>
                <td class="p-2">
                  <div id="files-upload">
                    <.live_file_input upload={@uploads.files} />
                  </div>

                  <%= for entry <- @uploads.files.entries do %>
                    <p class="text-sm text-gray-600 mt-1">
                      Selected: <%= entry.client_name %>
                    </p>
                  <% end %>

                  <!-- ficheiros já existentes (edit) -->
                  <%= if @recurso && @recurso.file_paths do %>
                    <p class="text-sm mt-2 font-semibold">Existing files:</p>
                    <ul class="list-disc ml-5 text-sm">
                      <%= for path <- (@recurso.file_paths || []) do %>
                        <li><%= Path.basename(path) %></li>
                      <% end %>
                    </ul>
                  <% end %>
                </td>
              </tr>

              <tr>
                <td colspan="2" class="p-4 text-center">
                  <button
                    type="submit"
                    class="hover:bg-green-700 text-white font-semibold px-4 py-2 rounded shadow transition"
                    style="background-color: #1F9149;"
                  >
                    <%= if @mode == :edit do %>
                      Update Resource
                    <% else %>
                      Add Resource
                    <% end %>
                  </button>
                  <.link navigate={~p"/resources"}
                    class="bg-[rgb(217,45,32)] hover:bg-[rgb(183,28,28)] text-white font-semibold px-4 py-2 rounded shadow transition"
                  >
                    Cancel
                  </.link>
                </td>
              </tr>

            </tbody>
          </table>
        </.form>
      </main>
    </div>
    <%= if @show_flash_model do %>
      <!-- Background -->
      <div class="fixed inset-0 z-40 bg-black/50 pointer-events-none"></div>

      <!-- Modal -->
      <div class="fixed inset-0 z-50 flex items-center justify-center pointer-events-auto">
        <div class="relative bg-white w-full max-w-3xl rounded-2xl shadow-2xl p-6">

          <!-- Close -->
          <button
            phx-click={if @show_flash_model == "er", do: "close_flash_model", else: "confirm_flash_model"}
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
              phx-click={if @show_flash_model == "er", do: "close_flash_model", else: "confirm_flash_model"}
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
