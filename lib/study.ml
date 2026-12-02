(** Seed the random number generator once. *)
let () = Random.self_init ()

type card = {
  question : string;
  answer : string;
}
(** A flashcard containing a question and answer. *)

(** The side currently showing. *)
type side =
  | Question
  | Answer

type t = {
  remaining : card list;
  finished : card list;
  showing : side;
}
(** The first card in [remaining] is the current card. *)

(** [init contents] parses CSV contents into an initial study state. Each row
    must contain a question followed by an answer. The deck must contain at
    least one card. *)
let init (contents : string) : t =
  let input = Csv.of_string ~has_header:false contents in
  let rows = Csv.input_all input in
  Csv.close_in input;
  let cards =
    List.map
      (fun row ->
        match row with
        | [ question; answer ] -> { question; answer }
        | _ -> invalid_arg "Study.init: each row must have two columns")
      rows
  in
  { remaining = cards; finished = []; showing = Question }

(** [flip state] switches the current card's side. If no cards remain, the state
    is unchanged. *)
let flip (state : t) : t =
  match state.remaining with
  | [] -> state
  | _ -> (
      match state.showing with
      | Question -> { state with showing = Answer }
      | Answer -> { state with showing = Question })

(** [next state] finishes the current card and shows the next question.
    @raise Invalid_argument if no cards remain. *)
let next (state : t) : t =
  match state.remaining with
  | [] -> invalid_arg "Study.next: no cards remaining"
  | current :: rest ->
      {
        remaining = rest;
        finished = current :: state.finished;
        showing = Question;
      }

(** [num_remaining state] includes the current card. *)
let num_remaining (state : t) : int = List.length state.remaining

(** [num_finished state] is the number of finished cards. *)
let num_finished (state : t) : int = List.length state.finished

(** [text state] is the current side's text or a completion message. *)
let text (state : t) : string =
  match state.remaining with
  | [] -> "You finished all the cards!"
  | current :: _ -> (
      match state.showing with
      | Question -> current.question
      | Answer -> current.answer)

(** [label state] identifies the current side or completion. *)
let label (state : t) : string =
  match state.remaining with
  | [] -> "Complete"
  | _ -> (
      match state.showing with
      | Question -> "Question"
      | Answer -> "Answer")

(** [restart state] restores and shuffles all cards, clears the finished pile,
    and shows a question. *)
let restart (state : t) : t =
  {
    remaining = BatList.shuffle (state.remaining @ state.finished);
    finished = [];
    showing = Question;
  }
