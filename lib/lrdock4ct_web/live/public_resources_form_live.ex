defmodule Lrdock4ctWeb.PublicResourcesLiveForm do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  def mount(params, session, socket) do
    admin_name = Map.get(session, "admin_username")
    linguagens = Ontology.list_linguagem()
    disciplinas = Ontology.list_disciplina()
    anos = Ontology.list_anoescolar()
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
     |> assign(:page_title, "New Learning Resource")
     |> allow_upload(:file,
        accept: ~w(.pdf .doc .docx .png .jpg),
        max_entries: 1
      )

     case params do
      %{"id" => id} ->
        recurso = Ontology.get_recurso!(id)

        socket =
          socket
          |> assign(:recurso, recurso)
          |> assign(:subjects_ids, Enum.map(recurso.subjects, & &1.id))
          |> assign(:languages_ids, Enum.map(recurso.languages, & &1.id))
          |> assign(:years_ids, Enum.map(recurso.years, & &1.id))
          |> assign(:concepts_ids, Enum.map(recurso.concepts, & &1.id))
          |> assign(:guidelines_ids, Enum.map(recurso.guidelines, & &1.id))
          |> assign(:subjects_names, Enum.map(recurso.subjects, & &1.nome))
          |> assign(:languages_names, Enum.map(recurso.languages, & &1.nome))
          |> assign(:years_names, Enum.map(recurso.years, & &1.nome))
          |> assign(:concepts_names, Enum.map(recurso.concepts, & &1.nome))
          |> assign(:guidelines_names, Enum.map(recurso.guidelines, & &1.nome))
          |> assign(:page_title, "Edit Learning Resource")
          |> assign(:mode, :edit)

        {:ok, socket}

      _ ->
        socket =
          socket
          |> assign(:recurso, nil)
          |> assign(:page_title, "New Learning Resource")
          |> assign(:mode, :new)

        {:ok, socket}
    end
  end

  def handle_event("validate", _params, socket) do
    {:noreply, socket}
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
      consume_uploaded_entries(socket, :file, fn %{path: path}, entry ->
        filename = "#{System.system_time(:millisecond)}_#{entry.client_name}"

        dest =
          Path.join([
            :code.priv_dir(:lrdock4ct),
            "static/uploads",
            filename
          ])

        File.mkdir_p!(Path.dirname(dest))
        File.cp!(path, dest)

        {:ok, "/uploads/" <> filename}
      end)

    new_file_path = List.first(uploaded_files)

    params =
      if new_file_path do
        # se estamos a editar e já existe ficheiro → apagar o antigo
        if socket.assigns.mode == :edit and socket.assigns.recurso.file_path do
          old_path =
            Path.join([
              :code.priv_dir(:lrdock4ct),
              "static",
              socket.assigns.recurso.file_path
            ])

          if File.exists?(old_path), do: File.rm(old_path)
        end

        Map.put(params, "file_path", new_file_path)
      else
        params
      end

     case socket.assigns.mode do
      :new ->
        case Lrdock4ct.Ontology.create_recurso(params) do
          {:ok, _recurso} ->
            {:noreply,
            socket
            |> put_flash(:info, "Resource created successfully")
            |> push_navigate(to: "/resources")}

          {:error, %Ecto.Changeset{} = changeset} ->

            {:noreply,
            socket
            |> put_flash(:error, "Error creating resource")
            |> assign(:changeset, changeset)}
        end
      :edit ->
        recurso = socket.assigns.recurso

        case Ontology.update_recurso(recurso, params) do
          {:ok, _} ->
            {:noreply,
            socket
            |> put_flash(:info, "Resource updated successfully")
            |> push_navigate(to: "/resources")}

          {:error, changeset} ->
            {:noreply, assign(socket, :changeset, changeset)}
        end
    end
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
          <div class="flex justify-center mt-6">
            <button class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">Upload cover image</button>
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
        <form phx-submit="save" phx-change="validate" enctype="multipart/form-data" class="bg-[#f4f5fb]">
          <table class="table-auto w-full border border-gray-300 text-sm">
            <tbody>
              <tr>
                <td class="p-2 font-semibold">Title</td>
                <td class="p-2">
                  <input type="text" name="title" value={if @recurso, do: @recurso.title, else: ""} class="w-full border rounded px-2 py-1" />
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Learning Objective</td>
                <td class="p-2">
                  <textarea type="text" name="objective" class="w-full border rounded px-2 py-1"><%=if @recurso, do: @recurso.objective, else: ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Description</td>
                <td class="p-2">
                  <textarea type="text" name="description" class="w-full border rounded px-2 py-1" ><%=if @recurso, do: @recurso.description, else: ""%></textarea>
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
                  <textarea type="text" name="materials" class="w-full border rounded px-2 py-1"><%=if @recurso, do: @recurso.materials, else: ""%></textarea>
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
                        </div>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>




              <tr>
                <td class="p-2 font-semibold">Requirements</td>
                <td class="p-2">
                  <textarea type="text" name="requirements" class="w-full border rounded px-2 py-1"><%=if @recurso, do: @recurso.requirements, else: ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Usage Rules</td>
                <td class="p-2">
                  <textarea type="text" name="usage_rules" class="w-full border rounded px-2 py-4"><%=if @recurso, do: @recurso.usage_rules, else: ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Evaluation Method</td>
                <td class="p-2">
                  <textarea type="text" name="evaluation_method" class="w-full border rounded px-2 py-4"><%=if @recurso, do: @recurso.evaluation_method, else: ""%></textarea>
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
                  <textarea type="text" name="duration" class="w-full border rounded px-2 py-1" ><%=if @recurso, do: @recurso.duration, else: ""%></textarea>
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
                  <textarea type="text" name="author" class="w-full border rounded px-2 py-1"><%=if @recurso, do: @recurso.author, else: ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Link</td>
                <td class="p-2">
                  <textarea type="text" name="link" class="w-full border rounded px-2 py-1"><%=if @recurso, do: @recurso.link, else: ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">File</td>
                <td class="p-2 space-y-2">

                  <!-- FICHEIRO ATUAL (modo edição) -->
                  <%= if @recurso && @recurso.file_path do %>
                    <div class="text-sm text-gray-700">
                      <span class="font-medium">Current file:</span>
                      <span class="ml-1">
                        <%= Path.basename(@recurso.file_path) %>
                      </span>
                      <a href={@recurso.file_path}
                        target="_blank"
                        class="inline-flex items-center gap-2 bg-green-600 hover:bg-green-700 text-white px-3 py-1.5 rounded shadow text-sm">
                        Download
                      </a>
                    </div>
                  <% end %>
                  <.live_file_input upload={@uploads.file} class="block" />
                  <%= for entry <- @uploads.file.entries do %>
                    <p class="text-sm text-gray-600 mt-1">
                      Selected: <%= entry.client_name %>
                    </p>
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
                      Create Resource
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
        </form>
      </main>
    </div>
    """
  end
end
