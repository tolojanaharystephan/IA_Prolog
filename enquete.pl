:- discontiguous has_motive/2.
:- discontiguous was_near_crime_scene/2.
:- discontiguous has_fingerprint_on_weapon/2.
:- discontiguous has_bank_transaction/2.
:- discontiguous owns_fake_identity/2.
:- discontiguous is_guilty/2.
:- discontiguous decision_path/3.
:- dynamic eyewitness_identification/2.

% Nos types de crimes
crime_type(assassinat).
crime_type(vol).
crime_type(escroquerie).

% La liste de tous les suspects
suspect(john).
suspect(mary).
suspect(alice).
suspect(bruno).
suspect(sophie).

% La liste des faits faits
has_motive(john, vol).
was_near_crime_scene(john, vol).
has_fingerprint_on_weapon(john, vol).

has_motive(mary, assassinat).
was_near_crime_scene(mary, assassinat).
has_fingerprint_on_weapon(mary, assassinat).

has_motive(alice, escroquerie).
has_bank_transaction(alice, escroquerie).

has_bank_transaction(bruno, escroquerie).
owns_fake_identity(sophie, escroquerie).

% Les règles de logique
is_guilty(Suspect, vol) :-
    has_motive(Suspect, vol),
    was_near_crime_scene(Suspect, vol),
    has_fingerprint_on_weapon(Suspect, vol).

is_guilty(Suspect, assassinat) :-
    has_motive(Suspect, assassinat),
    was_near_crime_scene(Suspect, assassinat),
    (   has_fingerprint_on_weapon(Suspect, assassinat)
    ;   eyewitness_identification(Suspect, assassinat)
    ).

is_guilty(Suspect, escroquerie) :-
    (   has_motive(Suspect, escroquerie)
    ;   has_bank_transaction(Suspect, escroquerie)
    ;   owns_fake_identity(Suspect, escroquerie)
    ).

% Chemin de décision
decision_path(Suspect, vol, Path) :-
    (has_motive(Suspect, vol) -> S1='Mobile détecté pour vol.' ; S1='Pas de mobile.'),
    (was_near_crime_scene(Suspect, vol) -> S2='Présence sur les lieux (vol).' ; S2='Absence sur les lieux.'),
    (has_fingerprint_on_weapon(Suspect, vol) -> S3='Empreintes trouvées.' ; S3='Pas d’empreintes.'),
    Path=[S1,S2,S3].

decision_path(Suspect, assassinat, Path) :-
    (has_motive(Suspect, assassinat) -> S1='Mobile détecté.' ; S1='Pas de mobile.'),
    (was_near_crime_scene(Suspect, assassinat) -> S2='Présence sur les lieux.' ; S2='Absence sur les lieux.'),
    (has_fingerprint_on_weapon(Suspect, assassinat) -> S3='Empreintes sur l’arme.' ;
     (eyewitness_identification(Suspect, assassinat) -> S3='Témoin identifié.' ; S3='Pas de preuve directe.')),
    Path=[S1,S2,S3].

decision_path(Suspect, escroquerie, Path) :-
    (has_motive(Suspect, escroquerie) -> S1='Mobile détecté.' ; S1='Pas de mobile.'),
    (has_bank_transaction(Suspect, escroquerie) -> S2='Transactions suspectes.' ; S2='Pas de transaction suspecte.'),
    (owns_fake_identity(Suspect, escroquerie) -> S3='Possède une fausse identité.' ; S3='Pas de fausse identité.'),
    Path=[S1,S2,S3].
