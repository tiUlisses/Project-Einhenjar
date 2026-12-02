extends Node
## Barramento de eventos global. Sistemas se falam por aqui sem se conhecer.

signal actor_died(actor: Node, killer: Node)
signal actor_damaged(actor: Node, amount: int, crit: bool)
signal actor_healed(actor: Node, amount: int)
signal loot_picked(player_id: int, item_id: String, amount: int)
signal interacted(player_id: int, target_id: String)
signal dialogue_requested(dialogue_id: String)
signal dialogue_finished(dialogue_id: String, choice: String)
signal objective_changed(text: String)
signal toast(text: String)
signal screen_shake(strength: float)
signal boss_bar(name: String, ratio: float, visible: bool)
