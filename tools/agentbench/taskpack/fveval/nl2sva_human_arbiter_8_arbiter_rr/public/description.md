# nl2sva_human / arbiter_8

## 指示(prompt,上游逐字)

that the first grant of the arbiter follows the Round Robin policy: start with 0th client and keep granting from 0 to n clients one by one except those that are not requesting, then wrap around. Use the signals 'tb_gnt','last_gnt', 'hold', and 'tb_req'.
