from lark import Lark, Transformer, v_args
import os
import sys
from sqlalchemy import create_engine, Column, Integer, String, ForeignKey, UniqueConstraint, DateTime
from sqlalchemy.orm import declarative_base, relationship, sessionmaker
from sqlalchemy.sql import func
from datetime import datetime, timezone

Base = declarative_base()
if len(sys.argv) > 1:
    file = sys.argv[1]
    layer = sys.argv[2]
else: 
    file = "OntoCnE.txt"
    layer = 1

camada_def = layer

class Conceito(Base):
    __tablename__ = "conceitos"
    id = Column(Integer, primary_key=True)
    nome = Column(String, unique=True, nullable=False)
    camada = Column(Integer)


class Entidade(Base):
    __tablename__ = "entidades"
    id = Column(Integer, primary_key=True)
    tipo = Column(String, nullable=False)
    conceito_id = Column(Integer, ForeignKey("conceitos.id"))
    individuo_id = Column(Integer, ForeignKey("individuos.id"))
    inserted_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)
    updated_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)
    
    conceito = relationship("Conceito")
    individuo = relationship("Individuo")


class Relacao(Base):
    __tablename__ = "relacoes"
    id = Column(Integer, primary_key=True)
    nome = Column(String, unique=True, nullable=False)
    camada = Column(Integer)

class Triplo(Base):
    __tablename__ = "triplos"

    id = Column(Integer, primary_key=True)

    sujeito_entidade_id = Column(Integer, ForeignKey("entidades.id"))
    relacao_id = Column(Integer, ForeignKey("relacoes.id"))
    objeto_entidade_id = Column(Integer, ForeignKey("entidades.id"))

    camada = Column(Integer)

    sujeito = relationship("Entidade", foreign_keys=[sujeito_entidade_id])
    relacao = relationship("Relacao")
    objeto = relationship("Entidade", foreign_keys=[objeto_entidade_id])

    __table_args__ = (
        UniqueConstraint(
            'sujeito_entidade_id',
            'relacao_id',
            'objeto_entidade_id',
            name='_triplo_uc'
        ),
    )

class Individuo(Base):
    __tablename__ = "individuos"

    id = Column(Integer, primary_key=True)
    nome = Column(String)
    camada = Column(Integer)

#class Individuo(Base):
#    __tablename__ = "individuos"
#    id = Column(Integer, primary_key=True)
#    nome = Column(String, nullable=False)
#    conceito_id = Column(Integer, ForeignKey("conceitos.id"))

#    conceito = relationship("Conceito", back_populates="individuos")


#quando lê a linha conceitos -> cria tabela conceitos e carrega nela os varios conceitos listados - talvez criar dic com os concitos


ontoFile = open(file, "r", encoding="utf8")

ontoCont = ontoFile.read()

grammar = '''

file: ONTOLOGIA nome conceitos individuos? relacoes triplos "."

ONTOLOGIA: "Ontologia"
nome: WORD

conceitos: "conceitos" "{" lista_conceitos "}"
lista_conceitos: conceito ("," conceito)*
conceito:WORD

individuos: "individuos" "{" lista_individuos "}"
lista_individuos: individuo ("," individuo)*
individuo: WORD WORD?

relacoes: "relacoes" "{" lista_relacoes "}"
lista_relacoes: relacao ("," relacao)*
relacao: WORD

triplos: "triplos" "{" lista_triplos "}"
lista_triplos: triplo (";" triplo)*
triplo: subject "=" "[" predicados "]"
predicados: predicado (";" predicado)* ";"?
predicado: verbo "=>" objeto

subject: WORD
verbo: WORD
objeto: WORD

WORD: /[\wÀ-ÖØ-öø-ÿ\-]+/


%import common.WS
%ignore WS

'''



class OntologiaTransformer(Transformer):
    
    def __init__(self):
        self.list_concepts = []
        self.list_individuals = ["recurso"] #ter um individuo por defeito - "recurso" para efeitos de teste;
        self.list_relations = ["isa", "subclasse", "iof", "instancia", "pof", "parte", "synonym", "sinonimo"]
        self.dic_errors = {}
        self.invalid_triples = []

    def nome(self, items):
        return str(items[0])

    def lista_conceitos(self, items):
        return [str(i) for i in items]

    def individuo(self, items):
        return tuple(str(i) for i in items)

    def individuoos(self, items):
        return items

    def lista_relacoes(self, items):
        return [str(i) for i in items]

    def predicados(self, items):
        return items

    def predicado(self, items):
        verbo, v_bool = items[0]
        objeto, o_bool = items[1]
        if v_bool and o_bool:
            res = (verbo, objeto, True)
        else: res = (verbo, objeto, False)
        return res

    def subject(self, items):
        subj = str(items[0])
        if subj in self.list_concepts:
            res = (subj, True)
        else:
            res = (subj, False)
            if subj in self.dic_errors:
                self.dic_errors[subj] +=1
            else: 
                self.dic_errors[subj] = 1
        return res

    def verbo(self, items):
        verb = str(items[0])
        if verb in self.list_relations:
            res = (verb, True)
        else:
            res = (verb, False)
            if verb in self.dic_errors:
                self.dic_errors[verb] +=1
            else: 
                self.dic_errors[verb] = 1
        return res

    def objeto(self, items):
        obj = str(items[0])
        if obj in self.list_concepts:
            res = (obj, True)
        else:
            res = (obj, False)
            if obj in self.dic_errors:
                self.dic_errors[obj] +=1
            else: 
                self.dic_errors[obj] = 1
        return res

    def triplo(self, items):
        (subject, s_bool) = items[0]
        predicates = items[1]
        valid_predicates = []
        for verb, obj, p_bool in predicates:
            if p_bool:
                valid_predicates.append((verb, obj))
            else: self.invalid_triples.append((subject, verb, obj))
        #print(predicates)
        if s_bool and valid_predicates:
            res = (subject, valid_predicates)
        else:
            if valid_predicates:
                for p in valid_predicates:
                    if p is not None:
                        verb,  obj = p
                        self.invalid_triples.append((subject, verb, obj))
            res = None
        return res

    def lista_triplos(self, items):
        return [t for t in items if t is not None]

    def conceitos(self, items):
        return items[0]

    def conceito(self, items):
        nome = str(items[0])
        self.list_concepts.append(nome)
        return nome

    def relacoes(self, items):
        return items[0]

    def relacao(self, items):
        nome = str(items[0])
        self.list_relations.append(nome)
        return nome


    def triplos(self, items):
        return items[0]

    def file(self, items):
        dados_onto =  {
            "nome": items[1],
            "conceitos": items[2],
            #"individuos": items[3] if len(items) == 6 else [], #Se for vazio não colocar
            "relacoes": items[-2],
            "triplos": items[-1],
        }
        for item in items:
            if isinstance(item, list) and item and isinstance(item[0], tuple):  # lista de tuplos (individuos)
                dados_onto["individuos"] = item
                break
        else:
            dados_onto["individuos"] = []  # nenhum indivíduo presente

        return dados_onto

def inserir_ontologia(dados, session):

    # ---- CONCEITOS + ENTIDADES ----
    for conceito_nome in dados["conceitos"]:
        conceito = session.query(Conceito).filter_by(nome=conceito_nome).first()

        if not conceito:
            conceito = Conceito(nome=conceito_nome, camada=camada_def)
            session.add(conceito)
            session.flush()

        entidade = session.query(Entidade).filter_by(conceito_id=conceito.id).first()

        if not entidade:
            session.add(Entidade(tipo="conceito", conceito_id=conceito.id))

    # ---- RELAÇÕES ----
    for rel in dados["relacoes"]:
        if not session.query(Relacao).filter_by(nome=rel).first():
            session.add(Relacao(nome=rel, camada=camada_def))

    session.commit()

    # ---- TRIPLOS ----
    for sujeito, predicados in dados["triplos"]:

        sujeito_ent = session.query(Entidade)\
            .join(Conceito, Entidade.conceito_id == Conceito.id)\
            .filter(Conceito.nome == sujeito)\
            .first()

        if not sujeito_ent:
            sujeito_ent = session.query(Entidade)\
                .join(Individuo, Entidade.individuo_id == Individuo.id)\
                .filter(Individuo.nome == sujeito)\
                .first()

        if not sujeito_ent:
            continue

        for verbo, objeto in predicados:

            rel = session.query(Relacao).filter_by(nome=verbo).first()

            objeto_ent = session.query(Entidade)\
                .join(Conceito, Entidade.conceito_id == Conceito.id)\
                .filter(Conceito.nome == objeto)\
                .first()

            if not objeto_ent:
                objeto_ent = session.query(Entidade)\
                    .join(Individuo, Entidade.individuo_id == Individuo.id)\
                    .filter(Individuo.nome == objeto)\
                    .first()

            if rel and objeto_ent:
                existe = session.query(Triplo).filter_by(
                    sujeito_entidade_id=sujeito_ent.id,
                    relacao_id=rel.id,
                    objeto_entidade_id=objeto_ent.id
                ).first()

                if not existe:
                    session.add(Triplo(
                        sujeito_entidade_id=sujeito_ent.id,
                        relacao_id=rel.id,
                        objeto_entidade_id=objeto_ent.id,
                        camada=camada_def
                    ))

    session.commit()

parser = Lark(grammar, start='file')

with open(file, 'r') as f:
    conteudo = f.read()

tree = parser.parse(conteudo)
transformer = OntologiaTransformer()
dados = transformer.transform(tree)

erros = transformer.dic_errors

if erros:
    n_erros = 0
    for word, count in erros.items():
        n_erros +=count
        print(f"A palavra {word} é usada {count} vezes mas não é declarada\n")
    
    if n_erros < 20:
        print("Triplos que usam palavras não declaradas:\n")
        invalid_triples = transformer.invalid_triples
        for suj, verb, pred in invalid_triples:
            print(f"{suj} --> {verb} --> {pred}")



#setup db
DATABASE_URL = os.getenv("PYTHON_DATABASE_URL")

engine = create_engine(DATABASE_URL)
Base.metadata.create_all(engine)

Session = sessionmaker(bind=engine)
session = Session()

inserir_ontologia(dados, session)


print("Ontologia carregada com sucesso na base de dados! ✅")
