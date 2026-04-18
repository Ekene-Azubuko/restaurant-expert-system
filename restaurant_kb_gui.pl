% --------------------------------------------------
% Restaurant Expert System (GUI KB)
% Dynamic filtering via chosen/2
% No ask/known prompts here
% --------------------------------------------------

:- dynamic chosen/2.
:- discontiguous restaurant/1, display_name/2.

:- use_module(library(lists)).

% ==================================================
% DOMAINS
% ==================================================

domain(cuisine, [italian, japanese, indian, mexican, korean, cafe, chinese, mediterranean, american]).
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
% SAME MOCK DATA AS restaurant_kb_ask.pl
% ==================================================

restaurant(pasta_haven).
restaurant(sushi_corner).
restaurant(spice_route).
restaurant(taco_trail).
restaurant(han_river_kitchen).
restaurant(green_bowl).
restaurant(dragon_wok).
restaurant(cedar_grill).
restaurant(burger_lab).
restaurant(moonlight_pizza).

display_name(pasta_haven, 'Pasta Haven').
display_name(sushi_corner, 'Sushi Corner').
display_name(spice_route, 'Spice Route').
display_name(taco_trail, 'Taco Trail').
display_name(han_river_kitchen, 'Han River Kitchen').
display_name(green_bowl, 'Green Bowl').
display_name(dragon_wok, 'Dragon Wok').
display_name(cedar_grill, 'Cedar Grill').
display_name(burger_lab, 'Burger Lab').
display_name(moonlight_pizza, 'Moonlight Pizza').

address(pasta_haven, '12 Market Street').
address(sushi_corner, '8 College Avenue').
address(spice_route, '21 Grand Road').
address(taco_trail, '5 Central Plaza').
address(han_river_kitchen, '44 River Lane').
address(green_bowl, '3 Library Square').
address(dragon_wok, '77 East Station Road').
address(cedar_grill, '19 Cedar Street').
address(burger_lab, '15 Union Square').
address(moonlight_pizza, '90 Sunset Avenue').

cuisine(pasta_haven, italian).
cuisine(sushi_corner, japanese).
cuisine(spice_route, indian).
cuisine(taco_trail, mexican).
cuisine(han_river_kitchen, korean).
cuisine(green_bowl, cafe).
cuisine(dragon_wok, chinese).
cuisine(cedar_grill, mediterranean).
cuisine(burger_lab, american).
cuisine(moonlight_pizza, italian).

budget(pasta_haven, medium).
budget(sushi_corner, medium).
budget(spice_route, low).
budget(taco_trail, low).
budget(han_river_kitchen, medium).
budget(green_bowl, low).
budget(dragon_wok, low).
budget(cedar_grill, medium).
budget(burger_lab, medium).
budget(moonlight_pizza, low).

distance(pasta_haven, near).
distance(sushi_corner, near).
distance(spice_route, moderate).
distance(taco_trail, near).
distance(han_river_kitchen, moderate).
distance(green_bowl, near).
distance(dragon_wok, far).
distance(cedar_grill, moderate).
distance(burger_lab, near).
distance(moonlight_pizza, far).

dietary_option(pasta_haven, none).
dietary_option(pasta_haven, vegetarian).
dietary_option(sushi_corner, none).
dietary_option(sushi_corner, vegetarian).
dietary_option(spice_route, none).
dietary_option(spice_route, vegetarian).
dietary_option(spice_route, vegan).
dietary_option(taco_trail, none).
dietary_option(taco_trail, vegetarian).
dietary_option(taco_trail, halal).
dietary_option(han_river_kitchen, none).
dietary_option(han_river_kitchen, halal).
dietary_option(green_bowl, none).
dietary_option(green_bowl, vegetarian).
dietary_option(green_bowl, vegan).
dietary_option(green_bowl, gluten_free).
dietary_option(dragon_wok, none).
dietary_option(dragon_wok, vegetarian).
dietary_option(cedar_grill, none).
dietary_option(cedar_grill, vegetarian).
dietary_option(cedar_grill, halal).
dietary_option(burger_lab, none).
dietary_option(moonlight_pizza, none).
dietary_option(moonlight_pizza, vegetarian).

meal_type(pasta_haven, lunch).
meal_type(pasta_haven, dinner).
meal_type(sushi_corner, lunch).
meal_type(sushi_corner, dinner).
meal_type(spice_route, lunch).
meal_type(spice_route, dinner).
meal_type(taco_trail, lunch).
meal_type(taco_trail, dinner).
meal_type(taco_trail, snack).
meal_type(han_river_kitchen, dinner).
meal_type(green_bowl, breakfast).
meal_type(green_bowl, lunch).
meal_type(green_bowl, snack).
meal_type(dragon_wok, lunch).
meal_type(dragon_wok, dinner).
meal_type(cedar_grill, lunch).
meal_type(cedar_grill, dinner).
meal_type(burger_lab, lunch).
meal_type(burger_lab, dinner).
meal_type(moonlight_pizza, dinner).
meal_type(moonlight_pizza, snack).

dining_mode(pasta_haven, dine_in).
dining_mode(pasta_haven, takeaway).
dining_mode(sushi_corner, dine_in).
dining_mode(sushi_corner, takeaway).
dining_mode(sushi_corner, delivery).
dining_mode(spice_route, dine_in).
dining_mode(spice_route, takeaway).
dining_mode(spice_route, delivery).
dining_mode(taco_trail, takeaway).
dining_mode(taco_trail, delivery).
dining_mode(han_river_kitchen, dine_in).
dining_mode(han_river_kitchen, takeaway).
dining_mode(green_bowl, dine_in).
dining_mode(green_bowl, takeaway).
dining_mode(dragon_wok, takeaway).
dining_mode(dragon_wok, delivery).
dining_mode(cedar_grill, dine_in).
dining_mode(cedar_grill, takeaway).
dining_mode(burger_lab, dine_in).
dining_mode(burger_lab, takeaway).
dining_mode(burger_lab, delivery).
dining_mode(moonlight_pizza, takeaway).
dining_mode(moonlight_pizza, delivery).

spice_level(pasta_haven, mild).
spice_level(sushi_corner, mild).
spice_level(spice_route, spicy).
spice_level(taco_trail, spicy).
spice_level(han_river_kitchen, spicy).
spice_level(green_bowl, mild).
spice_level(dragon_wok, medium).
spice_level(cedar_grill, medium).
spice_level(burger_lab, mild).
spice_level(moonlight_pizza, mild).

group_fit(pasta_haven, small_group).
group_fit(sushi_corner, solo).
group_fit(spice_route, small_group).
group_fit(taco_trail, solo).
group_fit(han_river_kitchen, large_group).
group_fit(green_bowl, solo).
group_fit(dragon_wok, small_group).
group_fit(cedar_grill, large_group).
group_fit(burger_lab, large_group).
group_fit(moonlight_pizza, small_group).

vibe_type(pasta_haven, cozy).
vibe_type(sushi_corner, casual).
vibe_type(spice_route, casual).
vibe_type(taco_trail, fast).
vibe_type(han_river_kitchen, trendy).
vibe_type(green_bowl, quiet).
vibe_type(dragon_wok, casual).
vibe_type(cedar_grill, cozy).
vibe_type(burger_lab, trendy).
vibe_type(moonlight_pizza, casual).

open_now(pasta_haven, yes).
open_now(sushi_corner, yes).
open_now(spice_route, yes).
open_now(taco_trail, yes).
open_now(han_river_kitchen, yes).
open_now(green_bowl, yes).
open_now(dragon_wok, no).
open_now(cedar_grill, yes).
open_now(burger_lab, yes).
open_now(moonlight_pizza, no).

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

assume_choice(A, V, Goal) :-
    assertz(chosen(A, V)),
    call(Goal),
    retract(chosen(A, V)).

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
    format(atom(Reason), 'distance match: ~w', [D]).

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