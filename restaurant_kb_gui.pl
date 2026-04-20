% --------------------------------------------------
% Restaurant Expert System (GUI KB)
% Dynamic filtering via chosen/2
% Knowledge base populated with real restaurants walkable from the Minerva
% residence hall at 2250 Van Ness Ave, San Francisco, CA 94109.
%
% Distance rubric (walking time from 2250 Van Ness Ave):
%   near      : up to 15 minutes
%   moderate  : 15 to 30 minutes
%   far       : more than 30 minutes
% walk_minutes/2 stores the estimated walking time for traceability.
% --------------------------------------------------

:- dynamic chosen/2.
:- discontiguous restaurant/1, display_name/2.

:- use_module(library(lists)).

% ==================================================
% DOMAINS
% ==================================================

domain(cuisine, [italian, indian, mexican, korean, chinese, mediterranean]).
domain(budget, [low, medium, high]).
domain(distance, [near, moderate, far]).
domain(dietary, [none, vegetarian, vegan, halal, gluten_free]).
domain(meal_type, [breakfast, lunch, dinner, snack]).
domain(dining_mode, [dine_in, takeaway, delivery]).
domain(spice, [mild, medium, spicy]).
domain(group_size, [solo, small_group, large_group]).
domain(vibe, [quiet, casual, trendy, cozy, fast]).
domain(open_now, [yes, no]).

% ==================================================
% RESTAURANTS (10 real venues near 2250 Van Ness Ave)
% ==================================================

restaurant(seven_hills).
restaurant(fiorella_polk).
restaurant(bonita_taqueria).
restaurant(el_super_burrito).
restaurant(kasa_indian).
restaurant(darbar).
restaurant(ssal).
restaurant(kkochi_bbq).
restaurant(mini_potstickers).
restaurant(ararat_kebab).

display_name(seven_hills, 'Seven Hills').
display_name(fiorella_polk, 'Fiorella Polk').
display_name(bonita_taqueria, 'Bonita Taqueria y Rotisserie').
display_name(el_super_burrito, 'El Super Burrito').
display_name(kasa_indian, 'Kasa Indian Eatery').
display_name(darbar, 'Darbar Restaurant').
display_name(ssal, 'Ssal').
display_name(kkochi_bbq, 'KKOCHI Grilled Korean BBQ').
display_name(mini_potstickers, 'Mini Potstickers').
display_name(ararat_kebab, 'Ararat Kebab & Gyros').

address(seven_hills, '1896 Hyde St, San Francisco, CA 94109').
address(fiorella_polk, '2238 Polk St, San Francisco, CA 94109').
address(bonita_taqueria, '2227 Polk St, San Francisco, CA 94109').
address(el_super_burrito, '1200 Polk St, San Francisco, CA 94109').
address(kasa_indian, '1356 Polk St, San Francisco, CA 94109').
address(darbar, '1412 Polk St, San Francisco, CA 94109').
address(ssal, '2226 Polk St, San Francisco, CA 94109').
address(kkochi_bbq, '807 Geary St, San Francisco, CA 94109').
address(mini_potstickers, '1639 Polk St, San Francisco, CA 94109').
address(ararat_kebab, '612 O''Farrell St, San Francisco, CA 94109').

% Estimated walking minutes from 2250 Van Ness Ave (for report traceability).
walk_minutes(seven_hills, 13).
walk_minutes(fiorella_polk, 6).
walk_minutes(bonita_taqueria, 6).
walk_minutes(el_super_burrito, 25).
walk_minutes(kasa_indian, 22).
walk_minutes(darbar, 20).
walk_minutes(ssal, 6).
walk_minutes(kkochi_bbq, 28).
walk_minutes(mini_potstickers, 17).
walk_minutes(ararat_kebab, 35).

cuisine(seven_hills, italian).
cuisine(fiorella_polk, italian).
cuisine(bonita_taqueria, mexican).
cuisine(el_super_burrito, mexican).
cuisine(kasa_indian, indian).
cuisine(darbar, indian).
cuisine(ssal, korean).
cuisine(kkochi_bbq, korean).
cuisine(mini_potstickers, chinese).
cuisine(ararat_kebab, mediterranean).

budget(seven_hills, high).
budget(fiorella_polk, medium).
budget(bonita_taqueria, medium).
budget(el_super_burrito, low).
budget(kasa_indian, low).
budget(darbar, medium).
budget(ssal, high).
budget(kkochi_bbq, medium).
budget(mini_potstickers, low).
budget(ararat_kebab, low).

distance(seven_hills, near).
distance(fiorella_polk, near).
distance(bonita_taqueria, near).
distance(el_super_burrito, moderate).
distance(kasa_indian, moderate).
distance(darbar, moderate).
distance(ssal, near).
distance(kkochi_bbq, moderate).
distance(mini_potstickers, moderate).
distance(ararat_kebab, far).

dietary_option(seven_hills, none).
dietary_option(seven_hills, vegetarian).
dietary_option(fiorella_polk, none).
dietary_option(fiorella_polk, vegetarian).
dietary_option(bonita_taqueria, none).
dietary_option(bonita_taqueria, vegetarian).
dietary_option(el_super_burrito, none).
dietary_option(el_super_burrito, vegetarian).
dietary_option(kasa_indian, none).
dietary_option(kasa_indian, vegetarian).
dietary_option(kasa_indian, vegan).
dietary_option(kasa_indian, gluten_free).
dietary_option(darbar, none).
dietary_option(darbar, vegetarian).
dietary_option(darbar, vegan).
dietary_option(ssal, none).
dietary_option(kkochi_bbq, none).
dietary_option(kkochi_bbq, vegetarian).
dietary_option(mini_potstickers, none).
dietary_option(mini_potstickers, vegetarian).
dietary_option(ararat_kebab, none).
dietary_option(ararat_kebab, vegetarian).
dietary_option(ararat_kebab, halal).

meal_type(seven_hills, dinner).
meal_type(fiorella_polk, lunch).
meal_type(fiorella_polk, dinner).
meal_type(bonita_taqueria, lunch).
meal_type(bonita_taqueria, dinner).
meal_type(el_super_burrito, lunch).
meal_type(el_super_burrito, dinner).
meal_type(el_super_burrito, snack).
meal_type(kasa_indian, lunch).
meal_type(kasa_indian, dinner).
meal_type(darbar, lunch).
meal_type(darbar, dinner).
meal_type(ssal, dinner).
meal_type(kkochi_bbq, dinner).
meal_type(mini_potstickers, lunch).
meal_type(mini_potstickers, dinner).
meal_type(mini_potstickers, snack).
meal_type(ararat_kebab, lunch).
meal_type(ararat_kebab, dinner).
meal_type(ararat_kebab, snack).

dining_mode(seven_hills, dine_in).
dining_mode(fiorella_polk, dine_in).
dining_mode(fiorella_polk, takeaway).
dining_mode(bonita_taqueria, dine_in).
dining_mode(bonita_taqueria, takeaway).
dining_mode(bonita_taqueria, delivery).
dining_mode(el_super_burrito, takeaway).
dining_mode(el_super_burrito, delivery).
dining_mode(kasa_indian, dine_in).
dining_mode(kasa_indian, takeaway).
dining_mode(kasa_indian, delivery).
dining_mode(darbar, dine_in).
dining_mode(darbar, takeaway).
dining_mode(ssal, dine_in).
dining_mode(kkochi_bbq, dine_in).
dining_mode(mini_potstickers, dine_in).
dining_mode(mini_potstickers, takeaway).
dining_mode(mini_potstickers, delivery).
dining_mode(ararat_kebab, takeaway).
dining_mode(ararat_kebab, delivery).

spice_level(seven_hills, mild).
spice_level(fiorella_polk, mild).
spice_level(bonita_taqueria, spicy).
spice_level(el_super_burrito, spicy).
spice_level(kasa_indian, spicy).
spice_level(darbar, spicy).
spice_level(ssal, medium).
spice_level(kkochi_bbq, spicy).
spice_level(mini_potstickers, medium).
spice_level(ararat_kebab, medium).

group_fit(seven_hills, small_group).
group_fit(fiorella_polk, small_group).
group_fit(bonita_taqueria, small_group).
group_fit(el_super_burrito, solo).
group_fit(kasa_indian, solo).
group_fit(darbar, small_group).
group_fit(ssal, small_group).
group_fit(kkochi_bbq, large_group).
group_fit(mini_potstickers, small_group).
group_fit(ararat_kebab, solo).

vibe_type(seven_hills, cozy).
vibe_type(fiorella_polk, casual).
vibe_type(bonita_taqueria, casual).
vibe_type(el_super_burrito, fast).
vibe_type(kasa_indian, fast).
vibe_type(darbar, cozy).
vibe_type(ssal, trendy).
vibe_type(kkochi_bbq, casual).
vibe_type(mini_potstickers, casual).
vibe_type(ararat_kebab, fast).

open_now(seven_hills, yes).
open_now(fiorella_polk, yes).
open_now(bonita_taqueria, yes).
open_now(el_super_burrito, yes).
open_now(kasa_indian, yes).
open_now(darbar, yes).
open_now(ssal, no).
open_now(kkochi_bbq, yes).
open_now(mini_potstickers, yes).
open_now(ararat_kebab, yes).

% ==================================================
% CURRENT GUI SELECTIONS
% ==================================================

selected(A, V) :- chosen(A, V).

% ==================================================
% RELEVANCE RULES FOR DYNAMIC QUESTIONING
% ==================================================

spice_relevant_cuisine(indian).
spice_relevant_cuisine(mexican).
spice_relevant_cuisine(korean).
spice_relevant_cuisine(chinese).

askable_relevant(cuisine).
askable_relevant(budget).
askable_relevant(distance).
askable_relevant(dietary).
askable_relevant(meal_type).
askable_relevant(dining_mode).
askable_relevant(open_now).

askable_relevant(spice) :-
    ( \+ chosen(cuisine, _) -> true
    ; chosen(cuisine, C), spice_relevant_cuisine(C)
    ).

askable_relevant(group_size) :-
    ( \+ chosen(dining_mode, _) -> true
    ; chosen(dining_mode, dine_in)
    ).

askable_relevant(vibe) :-
    ( \+ chosen(dining_mode, _) -> true
    ; chosen(dining_mode, dine_in)
    ).

% ==================================================
% CONDITIONAL CHECKS THAT SKIP UNSET ATTRIBUTES
% ==================================================

ok_cuisine_sel(R) :-
    ( selected(cuisine, C) -> cuisine(R, C)
    ; true ).

ok_budget_sel(R) :-
    ( selected(budget, B) -> budget(R, B)
    ; true ).

ok_distance_sel(R) :-
    ( selected(distance, D) -> distance(R, D)
    ; true ).

ok_dietary_sel(R) :-
    ( selected(dietary, none) -> true
    ; selected(dietary, D) -> dietary_option(R, D)
    ; true ).

ok_meal_type_sel(R) :-
    ( selected(meal_type, M) -> meal_type(R, M)
    ; true ).

ok_dining_mode_sel(R) :-
    ( selected(dining_mode, M) -> dining_mode(R, M)
    ; true ).

ok_spice_sel(R) :-
    ( askable_relevant(spice), selected(spice, S) -> spice_level(R, S)
    ; true ).

ok_group_size_sel(R) :-
    ( askable_relevant(group_size), selected(group_size, G) -> group_fit(R, G)
    ; true ).

ok_vibe_sel(R) :-
    ( askable_relevant(vibe), selected(vibe, V) -> vibe_type(R, V)
    ; true ).

ok_open_now_sel(R) :-
    ( selected(open_now, yes) -> open_now(R, yes)
    ; selected(open_now, no) -> true
    ; true ).

passes_sel(R) :-
    restaurant(R),
    ok_cuisine_sel(R),
    ok_budget_sel(R),
    ok_distance_sel(R),
    ok_dietary_sel(R),
    ok_meal_type_sel(R),
    ok_dining_mode_sel(R),
    ok_spice_sel(R),
    ok_group_size_sel(R),
    ok_vibe_sel(R),
    ok_open_now_sel(R).

candidate_restaurants(L) :-
    findall(R, passes_sel(R), L).

clear_choices :- retractall(chosen(_, _)).

recommend(Restaurant) :- passes_sel(Restaurant).

% ==================================================
% VIABLE OPTIONS / NEXT QUESTION
% ==================================================

% Always retract the assumed fact, even if Goal fails. Without this, a
% failing Goal leaves chosen(A, V) lingering in the database and blocks
% subsequent viable_option/2 iterations (\+ chosen(A, _) sees the leak).
assume_choice(A, V, Goal) :-
    assertz(chosen(A, V)),
    ( call(Goal) -> Outcome = yes ; Outcome = no ),
    retract(chosen(A, V)),
    Outcome == yes.

viable_option(A, V) :-
    askable_relevant(A),
    \+ chosen(A, _),
    domain(A, Options),
    member(V, Options),
    assume_choice(A, V, (candidate_restaurants(L), L \= [])).

viable_options(A, Viable, Disabled) :-
    domain(A, Options),
    findall(V, viable_option(A, V), Viable),
    subtract(Options, Viable, Disabled).

funnel_order([cuisine, budget, distance, dietary, meal_type, dining_mode, spice, group_size, vibe, open_now]).

next_question(A, Viable, Disabled) :-
    funnel_order(Order),
    member(A, Order),
    askable_relevant(A),
    \+ chosen(A, _),
    viable_options(A, Viable, Disabled),
    Viable \= [].

% ==================================================
% EXPLANATIONS
% ==================================================

reason_cuisine(R, Reason) :-
    selected(cuisine, C),
    cuisine(R, C),
    format(atom(Reason), 'cuisine match: ~w', [C]).

reason_budget(R, Reason) :-
    selected(budget, B),
    budget(R, B),
    format(atom(Reason), 'budget match: ~w', [B]).

reason_distance(R, Reason) :-
    selected(distance, D),
    distance(R, D),
    ( walk_minutes(R, M)
    -> format(atom(Reason), 'distance match: ~w (~w min walk)', [D, M])
    ;  format(atom(Reason), 'distance match: ~w', [D])
    ).

reason_dietary(R, Reason) :-
    selected(dietary, D),
    D \= none,
    dietary_option(R, D),
    format(atom(Reason), 'dietary match: ~w', [D]).

reason_meal_type(R, Reason) :-
    selected(meal_type, M),
    meal_type(R, M),
    format(atom(Reason), 'meal type match: ~w', [M]).

reason_dining_mode(R, Reason) :-
    selected(dining_mode, M),
    dining_mode(R, M),
    format(atom(Reason), 'dining mode match: ~w', [M]).

reason_spice(R, Reason) :-
    askable_relevant(spice),
    selected(spice, S),
    spice_level(R, S),
    format(atom(Reason), 'spice match: ~w', [S]).

reason_group_size(R, Reason) :-
    askable_relevant(group_size),
    selected(group_size, G),
    group_fit(R, G),
    format(atom(Reason), 'group size fit: ~w', [G]).

reason_vibe(R, Reason) :-
    askable_relevant(vibe),
    selected(vibe, V),
    vibe_type(R, V),
    format(atom(Reason), 'vibe match: ~w', [V]).

reason_open_now(R, 'open now match') :-
    selected(open_now, yes),
    open_now(R, yes).

explain_restaurant(R, Reasons) :-
    findall(Reason,
        ( reason_cuisine(R, Reason)
        ; reason_budget(R, Reason)
        ; reason_distance(R, Reason)
        ; reason_dietary(R, Reason)
        ; reason_meal_type(R, Reason)
        ; reason_dining_mode(R, Reason)
        ; reason_spice(R, Reason)
        ; reason_group_size(R, Reason)
        ; reason_vibe(R, Reason)
        ; reason_open_now(R, Reason)
        ),
        Raw),
    sort(Raw, Reasons).

recommend_with_reasons(R, Reasons) :-
    recommend(R),
    explain_restaurant(R, Reasons).
