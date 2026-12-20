# **Specification Document for `xcvr_ctrl` Module**

## **1. Module Overview**

The `xcvr_ctrl` (Transceiver Control) module is responsible for the initialization and configuration of a high-speed transceiver via a reconfiguration interface. It manages a state machine to apply a specific sequence of register read/write operations to internal transceiver configuration registers after the PLL has achieved lock. The configuration process includes PMA setup and an adaptation sequence, and it incorporates safety mechanisms to reset the sequence if PLL lock is lost.

---

## **2. Functional Description**

* The module operates in the `reconfig_clk` clock domain.
* It uses a 3-stage synchronizer to safely sample the asynchronous `pll_locked_in` signal.
* Once PLL lock is confirmed, it proceeds through a **12-state FSM** to:

  * Configure the PMA block
  * Initiate and verify initial adaptation
  * Start continuous adaptation
* The state machine interacts with the transceiver via an Avalon-style interface using address, read/write control signals, and data paths.
* If the PLL lock is lost at any time, the FSM resets to its idle state.

---

## **3. FSM (Finite State Machine)**

### **States:**

| State | Name                                         | Description                                |
| ----- | -------------------------------------------- | ------------------------------------------ |
| 0     | `STATE_IDLE`                                 | Wait for PLL lock to start initialization  |
| 1     | `STATE_LOAD_PMA_1`                           | Write PMA configuration                    |
| 2     | `STATE_LOAD_PMA_2`                           | Poll for PMA readiness                     |
| 3-6   | `STATE_INIT_ADAPT_1` to `STATE_INIT_ADAPT_4` | Perform and validate initial adaptation    |
| 7-10  | `STATE_CONT_ADAPT_1` to `STATE_CONT_ADAPT_4` | Perform and validate continuous adaptation |
| 11    | `STATE_DONE`                                 | Configuration complete, remains idle here  |

### **Transitions:**

* Transitions depend on:

  * PLL lock status
  * Reconfiguration waitrequest handling
  * Read-back value verification
  * Delay counter (used to stall between operations)
* If `pll_locked_in` is deasserted at any time, FSM transitions to `STATE_IDLE`.

---

## **4. Interface Description**

### **Clocks & Reset**

| Signal         | Direction | Width | Description                   |
| -------------- | --------- | ----- | ----------------------------- |
| `reconfig_clk` | Input     | 1     | Clock for reconfiguration FSM |
| `reconfig_rst` | Input     | 1     | Active-high synchronous reset |

### **PLL Status**

| Signal          | Direction | Width | Description                                |
| --------------- | --------- | ----- | ------------------------------------------ |
| `pll_locked_in` | Input     | 1     | Asynchronous indication that PLL is locked |

### **Transceiver Reconfiguration Interface**

| Signal                      | Direction | Width | Description                                     |
| --------------------------- | --------- | ----- | ----------------------------------------------- |
| `xcvr_reconfig_address`     | Output    | 19    | Address of transceiver register to access       |
| `xcvr_reconfig_read`        | Output    | 1     | Assert to read from transceiver                 |
| `xcvr_reconfig_write`       | Output    | 1     | Assert to write to transceiver                  |
| `xcvr_reconfig_readdata`    | Input     | 8     | Read-back data from transceiver                 |
| `xcvr_reconfig_writedata`   | Output    | 8     | Data to write to transceiver                    |
| `xcvr_reconfig_waitrequest` | Input     | 1     | Transceiver busy signal; stall until deasserted |

---

## **5. Internal Registers**

### **Control & Addressing**

| Name                        | Width | Description                              |
| --------------------------- | ----- | ---------------------------------------- |
| `reconfig_addr_reg`         | 19    | Current address for read/write           |
| `reconfig_read_en_reg`      | 1     | Asserted when issuing a read command     |
| `reconfig_write_en_reg`     | 1     | Asserted when issuing a write command    |
| `reconfig_wrdata_reg`       | 8     | Data to be written to transceiver        |
| `reconfig_rddata_reg`       | 8     | Captured read-back data from transceiver |
| `reconfig_rddata_valid_reg` | 1     | Valid flag for read-back data            |
| `delay_counter_reg`         | 16    | Stall counter used between operations    |

### **PLL Synchronization Chain**

| Name                   | Width | Description                         |
| ---------------------- | ----- | ----------------------------------- |
| `pll_locked_sync1_reg` | 1     | First-stage synchronizer            |
| `pll_locked_sync2_reg` | 1     | Second-stage synchronizer           |
| `pll_locked_sync3_reg` | 1     | Third-stage (used in FSM decisions) |

---

## **6. Reconfiguration Sequence Summary**

### **Initialization**

* Delay upon PLL lock: `delay_counter_reg <= 16'hFFFF`
* Start PMA configuration (`ADDR = 0x40143`, `DATA = 0x80`)
* Poll status register (`ADDR = 0x40144`, expect bit\[0]=1)

### **Initial Adaptation**

* Control (`ADDR = 0x200`, `DATA = 0xD2`)
* Parameters:

  * `ADDR = 0x201`, `DATA = 0x02`
  * `ADDR = 0x202`, `DATA = 0x01`
  * `ADDR = 0x203`, `DATA = 0x96`
* Poll adaptation status: `ADDR = 0x207`, expect `DATA = 0x80`

### **Continuous Adaptation**

* Control (`ADDR = 0x200`, `DATA = 0xF6`)
* Parameters:

  * `ADDR = 0x201`, `DATA = 0x01`
  * `ADDR = 0x202`, `DATA = 0x03`
  * `ADDR = 0x203`, `DATA = 0x96`
* Poll adaptation status: `ADDR = 0x207`, expect `DATA = 0x80`

---

## **7. Design Considerations**

* **Synchronous Design**: All logic is synchronous to `reconfig_clk`. Reset is synchronous.
* **Metastability Protection**: Asynchronous `pll_locked_in` is passed through a 3-stage synchronizer.
* **Waitrequest Handling**: FSM stalls during transceiver waitrequest; read/write signals are held until it deasserts.
* **Read Validity**: A valid flag tracks successful read completions.
* **Delay Handling**: A configurable delay counter stalls FSM transitions when needed.
* **Resilience**: FSM automatically returns to IDLE on PLL lock loss.

---

## **8. Reset Behavior**

* All registers are reset to known states on `reconfig_rst`.
* FSM starts in `STATE_IDLE`.

---
