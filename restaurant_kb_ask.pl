% --------------------------------------------------
% Restaurant Expert System (ask/known pattern)
% + numbered-menu domains
% + natural-language collection using token parsing
% --------------------------------------------------

:- dynamic known/3.
:- discontiguous restaurant/1, display_name/2.

:- use_module(library(lists)).

% ==================================================
% DOMAINS FOR NUMBERED MENUS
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
% RESTAURANTS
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

% ==================================================
% FACTS FOR THE 10 ASKABLES
% ==================================================

% 1. cuisine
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

% 2. budget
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

% 3. distance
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

% 4. dietary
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

% 5. meal_type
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

% 6. dining_mode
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

% 7. spice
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

% 8. group_size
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

% 9. vibe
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

% 10. open_now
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
% ASKABLE MECHANISM
% Python provides:
% read_py(+Attr, +Value, -YesNoAtom)
% ==================================================

ask(A, V) :- known(yes, A, V), !.
ask(A, V) :- known(_, A, V), !, fail.
ask(A, V) :-
    known(yes, A, V2),
    V \== V2,
    !, fail.
ask(A, V) :-
    read_py(A, V, Y),
    assertz(known(Y, A, V)),
    Y == yes.

% ==================================================
% DIRECT FILTERS USING ask/2
% ==================================================

ok_cuisine(R) :-
    ( ask(cuisine, italian), cuisine(R, italian)
    ; ask(cuisine, japanese), cuisine(R, japanese)
    ; ask(cuisine, indian), cuisine(R, indian)
    ; ask(cuisine, mexican), cuisine(R, mexican)
    ; ask(cuisine, korean), cuisine(R, korean)
    ; ask(cuisine, cafe), cuisine(R, cafe)
    ; ask(cuisine, chinese), cuisine(R, chinese)
    ; ask(cuisine, mediterranean), cuisine(R, mediterranean)
    ; ask(cuisine, american), cuisine(R, american)
    ).

ok_budget(R) :-
    ( ask(budget, low), budget(R, low)
    ; ask(budget, medium), budget(R, medium)
    ; ask(budget, high), budget(R, high)
    ).

ok_distance(R) :-
    ( ask(distance, near), distance(R, near)
    ; ask(distance, moderate), distance(R, moderate)
    ; ask(distance, far), distance(R, far)
    ).

ok_dietary(R) :-
    ( ask(dietary, none)
    ; ask(dietary, vegetarian), dietary_option(R, vegetarian)
    ; ask(dietary, vegan), dietary_option(R, vegan)
    ; ask(dietary, halal), dietary_option(R, halal)
    ; ask(dietary, gluten_free), dietary_option(R, gluten_free)
    ).

ok_meal_type(R) :-
    ( ask(meal_type, breakfast), meal_type(R, breakfast)
    ; ask(meal_type, lunch), meal_type(R, lunch)
    ; ask(meal_type, dinner), meal_type(R, dinner)
    ; ask(meal_type, snack), meal_type(R, snack)
    ).

ok_dining_mode(R) :-
    ( ask(dining_mode, dine_in), dining_mode(R, dine_in)
    ; ask(dining_mode, takeaway), dining_mode(R, takeaway)
    ; ask(dining_mode, delivery), dining_mode(R, delivery)
    ).

ok_spice(R) :-
    ( ask(spice, mild), spice_level(R, mild)
    ; ask(spice, medium), spice_level(R, medium)
    ; ask(spice, spicy), spice_level(R, spicy)
    ).

ok_group_size(R) :-
    ( ask(group_size, solo), group_fit(R, solo)
    ; ask(group_size, small_group), group_fit(R, small_group)
    ; ask(group_size, large_group), group_fit(R, large_group)
    ).

ok_vibe(R) :-
    ( ask(vibe, quiet), vibe_type(R, quiet)
    ; ask(vibe, casual), vibe_type(R, casual)
    ; ask(vibe, trendy), vibe_type(R, trendy)
    ; ask(vibe, cozy), vibe_type(R, cozy)
    ; ask(vibe, fast), vibe_type(R, fast)
    ).

ok_open_now(R) :-
    ( ask(open_now, yes), open_now(R, yes)
    ; ask(open_now, no)
    ).

% ==================================================
% MAIN RECOMMENDATION
% - exact matches only
% - all 10 askables included
% ==================================================

recommend(Restaurant) :-
    restaurant(Restaurant),
    ok_cuisine(Restaurant),
    ok_budget(Restaurant),
    ok_distance(Restaurant),
    ok_dietary(Restaurant),
    ok_meal_type(Restaurant),
    ok_dining_mode(Restaurant),
    ok_spice(Restaurant),
    ok_group_size(Restaurant),
    ok_vibe(Restaurant),
    ok_open_now(Restaurant).

% ==================================================
% NATURAL-LANGUAGE COLLECTION
% Python provides:
% read_line_py(+Attr, -LineAtom)
% ==================================================

ask_order([cuisine, budget, distance, dietary, meal_type, dining_mode, spice, group_size, vibe, open_now]).

collect_nl_preferences :-
    retractall(known(_,_,_)),
    ask_order(Attrs),
    forall(member(A, Attrs), ask_one_nl(A)).

ask_one_nl(A) :-
    read_line_py(A, S),
    tokens_lower(S, Toks),
    ( nl_value(A, V, Toks)
    -> assertz(known(yes, A, V))
    ;  default_value(A, Vd),
       assertz(known(yes, A, Vd))
    ).

default_value(cuisine, italian).
default_value(budget, medium).
default_value(distance, near).
default_value(dietary, none).
default_value(meal_type, lunch).
default_value(dining_mode, dine_in).
default_value(spice, mild).
default_value(group_size, small_group).
default_value(vibe, casual).
default_value(open_now, yes).

nl_value(cuisine, V, T) :- cuisine_tokens(V, T).
nl_value(budget, V, T) :- budget_tokens(V, T).
nl_value(distance, V, T) :- distance_tokens(V, T).
nl_value(dietary, V, T) :- dietary_tokens(V, T).
nl_value(meal_type, V, T) :- meal_tokens(V, T).
nl_value(dining_mode, V, T) :- mode_tokens(V, T).
nl_value(spice, V, T) :- spice_tokens(V, T).
nl_value(group_size, V, T) :- group_tokens(V, T).
nl_value(vibe, V, T) :- vibe_tokens(V, T).
nl_value(open_now, V, T) :- open_tokens(V, T).

tokens_lower(LineAtom, Tokens) :-
    atom_string(LineAtom, Str),
    split_string(Str, " ,.!?;:-_/\\\t\n", " \t\n", Words),
    maplist(string_lower, Words, Lowers),
    maplist(atom_string, Tokens, Lowers).

any_token(Tokens, Syns) :-
    member(S, Syns),
    member(S, Tokens),
    !.

% cuisine
cuisine_tokens(italian, T) :- any_token(T, [italian, pasta, pizza]).
cuisine_tokens(japanese, T) :- any_token(T, [japanese, sushi, ramen]).
cuisine_tokens(indian, T) :- any_token(T, [indian, curry]).
cuisine_tokens(mexican, T) :- any_token(T, [mexican, tacos, burrito]).
cuisine_tokens(korean, T) :- any_token(T, [korean, bbq, kimchi]).
cuisine_tokens(cafe, T) :- any_token(T, [cafe, coffee, salad, bowl]).
cuisine_tokens(chinese, T) :- any_token(T, [chinese, noodles, dumplings]).
cuisine_tokens(mediterranean, T) :- any_token(T, [mediterranean, grill, kebab, hummus]).
cuisine_tokens(american, T) :- any_token(T, [american, burger]).

% budget
budget_tokens(low, T) :- any_token(T, [cheap, low, affordable, budget]).
budget_tokens(high, T) :- any_token(T, [expensive, fancy, premium, high]).
budget_tokens(medium, T) :- \+ budget_tokens(low, T), \+ budget_tokens(high, T).

% distance
distance_tokens(near, T) :- any_token(T, [near, nearby, close, walkable]).
distance_tokens(far, T) :- any_token(T, [far, farther, distant, long]).
distance_tokens(moderate, T) :- \+ distance_tokens(near, T), \+ distance_tokens(far, T).

% dietary
dietary_tokens(none, T) :- any_token(T, [none, anything, whatever, no]).
dietary_tokens(vegetarian, T) :- any_token(T, [vegetarian, veggie]).
dietary_tokens(vegan, T) :- any_token(T, [vegan]).
dietary_tokens(halal, T) :- any_token(T, [halal]).
dietary_tokens(gluten_free, T) :- any_token(T, [gluten, glutenfree, gluten_free]).

% meal type
meal_tokens(breakfast, T) :- any_token(T, [breakfast, morning, brunch]).
meal_tokens(lunch, T) :- any_token(T, [lunch, noon]).
meal_tokens(dinner, T) :- any_token(T, [dinner, evening, night]).
meal_tokens(snack, T) :- any_token(T, [snack, quick, bite]).

% mode
mode_tokens(dine_in, T) :- any_token(T, [dine, dinein, sit, inside]).
mode_tokens(takeaway, T) :- any_token(T, [takeaway, takeout, pickup]).
mode_tokens(delivery, T) :- any_token(T, [delivery, delivered]).

% spice
spice_tokens(mild, T) :- any_token(T, [mild, gentle, not, plain]).
spice_tokens(spicy, T) :- any_token(T, [spicy, hot, fiery]).
spice_tokens(medium, T) :- \+ spice_tokens(mild, T), \+ spice_tokens(spicy, T).

% group size
group_tokens(solo, T) :- any_token(T, [solo, alone, myself, one]).
group_tokens(large_group, T) :- any_token(T, [large, group, many, team, party]).
group_tokens(small_group, T) :- \+ group_tokens(solo, T), \+ group_tokens(large_group, T).

% vibe
vibe_tokens(quiet, T) :- any_token(T, [quiet, calm, peaceful, study]).
vibe_tokens(casual, T) :- any_token(T, [casual, relaxed, easy]).
vibe_tokens(trendy, T) :- any_token(T, [trendy, modern, stylish]).
vibe_tokens(cozy, T) :- any_token(T, [cozy, intimate, warm]).
vibe_tokens(fast, T) :- any_token(T, [fast, quick, hurry]).

% open now
open_tokens(yes, T) :- any_token(T, [yes, open, now, currently]).
open_tokens(no, T) :- any_token(T, [no, later, anytime]).