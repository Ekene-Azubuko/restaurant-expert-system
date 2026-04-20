% --------------------------------------------------
% Restaurant Expert System (ask/known pattern)
% + numbered-menu domains
% + natural-language collection using token parsing
% Knowledge base populated with real restaurants walkable from the Minerva
% residence hall at 2250 Van Ness Ave, San Francisco, CA 94109.
%
% Distance rubric (walking time from 2250 Van Ness Ave):
%   near      : up to 15 minutes
%   moderate  : 15 to 30 minutes
%   far       : more than 30 minutes
% walk_minutes/2 stores the estimated walking time for traceability.
% --------------------------------------------------

:- dynamic known/3.
:- discontiguous restaurant/1, display_name/2.

:- use_module(library(lists)).

% ==================================================
% DOMAINS FOR NUMBERED MENUS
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

% ==================================================
% FACTS FOR THE 10 ASKABLES
% ==================================================

% 1. cuisine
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

% 2. budget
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

% 3. distance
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

% 4. dietary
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

% 5. meal_type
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

% 6. dining_mode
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

% 7. spice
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

% 8. group_size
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

% 9. vibe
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

% 10. open_now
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
    ; ask(cuisine, indian), cuisine(R, indian)
    ; ask(cuisine, mexican), cuisine(R, mexican)
    ; ask(cuisine, korean), cuisine(R, korean)
    ; ask(cuisine, chinese), cuisine(R, chinese)
    ; ask(cuisine, mediterranean), cuisine(R, mediterranean)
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

% cuisine (6 values only; japanese/cafe/american removed)
cuisine_tokens(italian, T) :- any_token(T, [italian, pasta, pizza]).
cuisine_tokens(indian, T) :- any_token(T, [indian, curry, tikka, masala]).
cuisine_tokens(mexican, T) :- any_token(T, [mexican, tacos, burrito, taqueria]).
cuisine_tokens(korean, T) :- any_token(T, [korean, bbq, kimchi, bulgogi]).
cuisine_tokens(chinese, T) :- any_token(T, [chinese, noodles, dumplings, potstickers]).
cuisine_tokens(mediterranean, T) :- any_token(T, [mediterranean, grill, kebab, gyros, hummus]).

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
