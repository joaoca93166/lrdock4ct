import spacy
from spacy.matcher import PhraseMatcher
from collections import defaultdict

nlp = spacy.load("en_core_web_sm")


ambiguidades = ["LANGUAGE"]

dicSearch = {
    "type": ["video", "text", "game", "book"],
    "subject": ["maths", "biology", "english", "science", "Computational Thinking"],
    "year": ["year1", "year2", "year3"],
    "language": ["portuguese", "english", "spanish"]
}

searchtext = "video or book to train Computational Thinking during english class"

searchtokend = nlp(searchtext.lower())

#resolver ambidguidades

for ent in searchtokend.ents:
    print(ent.text, ent.label_)

def construir_phrase_matchers(dicSearch):
    matchers = {}
    for campo, termos in dicSearch.items():
        matcher = PhraseMatcher(nlp.vocab, attr="LEMMA")
        patterns = [nlp(termo.lower()) for termo in termos]
        matcher.add(campo, patterns)
        matchers[campo] = matcher
    return matchers

matchers = construir_phrase_matchers(dicSearch)

def solv_ambiguous(deps, valor, ent_label):
    disambig = ""
    if ent_label == "LANGUAGE":
        if deps == "pobj":
            disambig = "language"
        else:
            disambig = "subject"

    return disambig



def extrair_entidades_avancado(texto, matchers):
    doc = nlp(texto.lower())
    entidades = defaultdict(list)
    tokens_deps = []

    for token in doc:
        tokens_deps.append(token.dep_)

    for campo, matcher in matchers.items():
        matches = matcher(doc)

        for match_id, start, end in matches:
            valor = doc[start:end]
            deps = tokens_deps[start:end]
            for ent in valor.ents:
                ent_label = ent.label_
                if ent_label in ambiguidades:
                    disambig = solv_ambiguous(deps, valor, ent_label)
            lemmas = []
            for token in valor:
                lemmas.append(token.lemma_)
            lemma = " ".join(lemmas)
            if lemma not in entidades[campo]:
                entidades[campo].append(lemma)
                
    return dict(entidades)


ents = extrair_entidades_avancado(searchtext, matchers)

def gerar_dsl(entidades):
    partes = []
    for campo, valores in entidades.items():
        if len(valores) == 1:
            valor = valores[0]
            if " " in valor:
                valor = f'"{valor}"'
            partes.append(f"{campo}: {valor}")
        else:
            part = []
            for valor in valores:
                if " " in valor:
                    valor = f'"{valor}"'
                part.append(f"{campo}: {valor}")
            partes.append("(" + " OR ".join(part) + ")")
    return " AND ".join(partes)



dsltext = gerar_dsl(ents)

print(dsltext)
