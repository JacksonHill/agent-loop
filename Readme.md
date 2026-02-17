# Basic coding agent approach. 
Main loop controlled by agent_loop.sh script.
LLM execution done by codex.
Iteration limit for spending control.
$DONE_FLAG as a circuit breaker.

Tested with current task.md. Application was completed after about 5-10 iterations.
Task.md should contain more info than current file - agent has to figure out 
the directory layout, deal with import problems, and pytest configuration, which
may be avoided - so either be more specific about the task, or create another
file(skill) with the description of application architecture. 

Circuit breaker should be added, when agent would like to install dependencies.
Currently you have to break the loop, to not waste the tokens.
