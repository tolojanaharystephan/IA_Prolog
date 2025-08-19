:- use_module(library(http/http_server)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_parameters)).
:- use_module(library(http/html_write)).

% Configuration encodage
:- set_prolog_flag(encoding, utf8).

:- consult('enquete.pl').

:- http_handler(root(.), home_page, []).
:- http_handler(root(decision), decision_page, []).

server :- http_server(http_dispatch, [port(8010)]).

% Encodage des caractères français
encode_french(Text, Encoded) :-
    atom_string(Text, String),
    string_codes(String, Codes),
    encode_chars(Codes, EncodedCodes),
    string_codes(EncodedString, EncodedCodes),
    atom_string(Encoded, EncodedString).

encode_chars([], []).
encode_chars([233|T], [38,35,50,51,51,59|ET]) :- !, encode_chars(T, ET). % é -> &#233;
encode_chars([232|T], [38,35,50,51,50,59|ET]) :- !, encode_chars(T, ET). % è -> &#232;
encode_chars([224|T], [38,35,50,50,52,59|ET]) :- !, encode_chars(T, ET). % à -> &#224;
encode_chars([231|T], [38,35,50,51,49,59|ET]) :- !, encode_chars(T, ET). % ç -> &#231;
encode_chars([244|T], [38,35,50,52,52,59|ET]) :- !, encode_chars(T, ET). % ô -> &#244;
encode_chars([234|T], [38,35,50,51,52,59|ET]) :- !, encode_chars(T, ET). % ê -> &#234;
encode_chars([H|T], [H|ET]) :- encode_chars(T, ET).

home_page(_Request) :-
    findall(Cr, crime_type(Cr), Crimes),
    format('Content-Type: text/html; charset=UTF-8~n~n'),
    format('<!DOCTYPE html>~n<html lang="fr">~n'),
    format('<head>~n'),
    format('<meta charset="UTF-8">~n'),
    format('<meta name="viewport" content="width=device-width, initial-scale=1.0">~n'),
    format('<title>Enqu&#234;te Polici&#232;re - Syst&#232;me Expert</title>~n'),
    print_styles,
    format('</head>~n<body>~n'),
    print_header,
    format('<div class="container">~n'),
    format('<div class="hero-section">~n'),
    format('<h1 class="hero-title">&#128269; Syst&#232;me Expert d\'Enqu&#234;te Polici&#232;re</h1>~n'),
    format('<p class="hero-subtitle">Analysez les preuves et d&#233;terminez la culpabilit&#233; des suspects</p>~n'),
    format('</div>~n'),
    format('<div class="form-card">~n'),
    format('<h2 class="form-title">S&#233;lectionner un Crime</h2>~n'),
    format('<form action="/decision" method="GET" class="crime-form">~n'),
    format('<div class="form-group">~n'),
    format('<label for="crime" class="form-label">Type de crime :</label>~n'),
    format('<select name="crime" class="form-select">~n'),
    print_options(Crimes),
    format('</select>~n'),
    format('</div>~n'),
    format('<button type="submit" class="btn-primary">~n'),
    format('<span class="btn-icon">&#9878;</span>~n'),
    format('<span>Analyser l\'Enqu&#234;te</span>~n'),
    format('</button>~n'),
    format('</form>~n'),
    format('</div>~n'),
    format('</div>~n'),
    format('</body>~n</html>~n').

decision_page(Request) :-
    http_parameters(Request,[crime(Crime,[])]),
    findall(
        row(Suspect, Verdict, Path),
        (suspect(Suspect),
         (is_guilty(Suspect, Crime) -> Verdict='Coupable' ; Verdict='Innocent'),
         decision_path(Suspect, Crime, Path)
        ),
        Rows),
    format('Content-Type: text/html; charset=UTF-8~n~n'),
    format('<!DOCTYPE html>~n<html lang="fr">~n'),
    format('<head>~n'),
    format('<meta charset="UTF-8">~n'),
    format('<meta name="viewport" content="width=device-width, initial-scale=1.0">~n'),
    format('<title>R&#233;sultat de l\'Enqu&#234;te</title>~n'),
    print_styles,
    format('</head>~n<body>~n'),
    print_header,
    format('<div class="container">~n'),
    format('<div class="result-header">~n'),
    format('<h1 class="result-title">&#128221; R&#233;sultat pour : <span class="crime-type">~w</span></h1>~n', [Crime]),
    format('<div class="back-nav">~n'),
    format('<a href="/" class="btn-secondary">~n'),
    format('<span class="btn-icon">&#11178;</span>~n'),
    format('<span>Nouvelle Enqu&#234;te</span>~n'),
    format('</a>~n'),
    format('</div>~n'),
    format('</div>~n'),
    format('<div class="results-grid">~n'),
    print_results(Rows),
    format('</div>~n'),
    format('</div>~n'),
    format('</body>~n</html>~n').

print_options([]).
print_options([H|T]) :-
    format('<option value="~w">~w</option>~n', [H, H]),
    print_options(T).

print_results([]).
print_results([row(Suspect,Verdict,Path)|T]) :-
    (Verdict = 'Coupable' -> VerdictClass = 'guilty' ; VerdictClass = 'innocent'),
    format('<div class="suspect-card">~n'),
    format('<div class="card-header">~n'),
    format('<h3 class="suspect-name">&#128100; ~w</h3>~n', [Suspect]),
    format('<div class="~w">~n', [VerdictClass]),
    format('<span class="verdict-badge">~w</span>~n', [Verdict]),
    format('</div>~n'),
    format('</div>~n'),
    format('<div class="card-body">~n'),
    format('<h4 class="evidence-title">&#128269; Preuves analys&#233;es :</h4>~n'),
    format('<ul class="evidence-list">~n'),
    print_evidence(Path),
    format('</ul>~n'),
    format('</div>~n'),
    format('</div>~n'),
    print_results(T).

print_evidence([]).
print_evidence([H|T]) :-
    format('<li class="evidence-item">~n'),
    format('<span class="evidence-bullet">&#9654;</span>~n'),
    format('<span class="evidence-text">~w</span>~n', [H]),
    format('</li>~n'),
    print_evidence(T).

print_header :-
    format('<div class="header-bg">~n'),
    format('<div class="header-pattern"></div>~n'),
    format('</div>~n').

print_styles :-
    format('<style>~n'),
    format('* { margin: 0; padding: 0; box-sizing: border-box; }~n'),
    format('body { font-family: "Segoe UI", Tahoma, Geneva, Verdana, sans-serif; background: linear-gradient(135deg, #667eea 0%%, #764ba2 100%%); min-height: 100vh; color: #2c3e50; line-height: 1.6; }~n'),
    format('.header-bg { position: absolute; top: 0; left: 0; right: 0; height: 200px; background: linear-gradient(135deg, rgba(102, 126, 234, 0.9), rgba(118, 75, 162, 0.9)); z-index: -1; }~n'),
    format('.header-pattern { background-image: radial-gradient(circle, rgba(255,255,255,0.1) 2px, transparent 2px); background-size: 30px 30px; width: 100%%; height: 100%%; opacity: 0.3; }~n'),
    format('.container { max-width: 1200px; margin: 0 auto; padding: 40px 20px; }~n'),
    format('.hero-section { text-align: center; margin-bottom: 0px; color: white; padding: 60px 0; }~n'),
    format('.hero-title { font-size: 3.5rem; font-weight: 700; margin-bottom: 20px; text-shadow: 2px 2px 4px rgba(0,0,0,0.3); animation: fadeInUp 0.8s ease-out; }~n'),
    format('.hero-subtitle { font-size: 1.3rem; opacity: 0.9; max-width: 600px; margin: 0 auto; animation: fadeInUp 0.8s ease-out 0.2s both; }~n'),
    format('.form-card { background: white; border-radius: 20px; padding: 40px; box-shadow: 0 20px 40px rgba(0,0,0,0.1); max-width: 500px; margin: 0 auto; animation: fadeInUp 0.8s ease-out 0.4s both; border: 1px solid rgba(255,255,255,0.2); backdrop-filter: blur(10px); }~n'),
    format('.form-title { text-align: center; color: #2c3e50; margin-bottom: 30px; font-size: 1.8rem; font-weight: 600; }~n'),
    format('.form-group { margin-bottom: 25px; }~n'),
    format('.form-label { display: block; margin-bottom: 8px; font-weight: 600; color: #555; font-size: 1.1rem; }~n'),
    format('.form-select { width: 100%%; padding: 15px 20px; border: 2px solid #e1e8ed; border-radius: 12px; font-size: 16px; background: white; transition: all 0.3s ease; }~n'),
    format('.form-select:focus { outline: none; border-color: #667eea; box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1); transform: translateY(-2px); }~n'),
    format('.btn-primary { width: 100%%; background: linear-gradient(135deg, #667eea 0%%, #764ba2 100%%); color: #667eea; border: none; padding: 18px 30px; border-radius: 12px; font-size: 1.1rem; font-weight: 600; cursor: pointer; transition: all 0.3s ease; display: flex; align-items: center; justify-content: center; gap: 10px; text-transform: uppercase; letter-spacing: 0.5px; }~n'),
    format('.btn-primary:hover { transform: translateY(-3px); box-shadow: 0 15px 30px rgba(102, 126, 234, 0.3); }~n'),
    format('.btn-secondary { background: rgba(255,255,255,0.9); color: #667eea; border: 2px solid rgba(255,255,255,0.3); padding: 12px 24px; border-radius: 10px; text-decoration: none; font-weight: 600; transition: all 0.3s ease; display: inline-flex; align-items: center; gap: 8px; backdrop-filter: blur(10px); }~n'),
    format('.btn-secondary:hover { background: white; transform: translateY(-2px); box-shadow: 0 10px 20px rgba(0,0,0,0.1); }~n'),
    format('.btn-icon { font-size: 1.2em; }~n'),
    format('.result-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 40px; padding: 30px 0; }~n'),
    format('.result-title { color: white; font-size: 2.5rem; font-weight: 700; text-shadow: 2px 2px 4px rgba(0,0,0,0.3); }~n'),
    format('.crime-type { background: rgba(255,255,255,0.2); padding: 8px 16px; border-radius: 8px; text-transform: uppercase; font-weight: 800; letter-spacing: 1px; }~n'),
    format('.results-grid { display: grid; gap: 25px; grid-template-columns: repeat(auto-fit, minmax(400px, 1fr)); }~n'),
    format('.suspect-card { background: white; border-radius: 20px; overflow: hidden; box-shadow: 0 15px 35px rgba(0,0,0,0.1); transition: all 0.3s ease; border: 1px solid rgba(255,255,255,0.2); }~n'),
    format('.suspect-card:hover { transform: translateY(-8px); box-shadow: 0 25px 50px rgba(0,0,0,0.15); }~n'),
    format('.card-header { padding: 25px; background: linear-gradient(135deg, #f8f9fa, #e9ecef); display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #e9ecef; }~n'),
    format('.suspect-name { font-size: 1.5rem; font-weight: 700; color: #2c3e50; margin: 0; }~n'),
    format('.verdict-badge { padding: 8px 20px; border-radius: 25px; font-weight: 700; font-size: 0.9rem; text-transform: uppercase; letter-spacing: 0.5px; }~n'),
    format('.guilty .verdict-badge { background: linear-gradient(135deg, #e74c3c, #c0392b); color: white; animation: pulse 2s infinite; }~n'),
    format('.innocent .verdict-badge { background: linear-gradient(135deg, #27ae60, #229954); color: white; }~n'),
    format('.card-body { padding: 25px; }~n'),
    format('.evidence-title { color: #34495e; margin-bottom: 20px; font-size: 1.2rem; font-weight: 600; }~n'),
    format('.evidence-list { list-style: none; padding: 0; }~n'),
    format('.evidence-item { display: flex; align-items: flex-start; gap: 12px; padding: 12px 0; border-bottom: 1px solid #f1f2f6; transition: all 0.3s ease; }~n'),
    format('.evidence-item:last-child { border-bottom: none; }~n'),
    format('.evidence-item:hover { background: rgba(102, 126, 234, 0.05); padding-left: 10px; border-radius: 8px; }~n'),
    format('.evidence-bullet { color: #667eea; font-weight: bold; margin-top: 2px; }~n'),
    format('.evidence-text { flex: 1; color: #555; line-height: 1.5; }~n'),
    format('@keyframes fadeInUp { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }~n'),
    format('@keyframes pulse { 0%%, 100%% { transform: scale(1); } 50%% { transform: scale(1.05); } }~n'),
    format('@media (max-width: 768px) { .container { padding: 20px 15px; } .hero-title { font-size: 2.5rem; } .form-card { padding: 30px 20px; } .result-header { flex-direction: column; gap: 20px; text-align: center; } .result-title { font-size: 2rem; } .results-grid { grid-template-columns: 1fr; } }~n'),
    format('</style>~n').