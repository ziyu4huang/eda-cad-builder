from PySpice.Spice.Netlist import Circuit

circuit = Circuit('718')

circuit.M('2', 'vout1', 'vref1', 'ib2', 'vdd', 'pmos', l='130n', w='720n')
circuit.M('3', 'net020', 'vin1', 'ib1', 'vdd', 'pmos', l='130n', w='1.92u')
circuit.M('0', 'net020', 'vin2', 'ib4', 'vdd', 'pmos', l='130n', w='960n')
circuit.M('1', 'vout1', 'vref1', 'ib3', 'vdd', 'pmos', l='720n', w='2.88u')
circuit.M('4', 'vout1', 'vout1', 'vss', 'vss', 'nmos', l='500n', w='1.92u')
circuit.M('5', 'net020', 'net020', 'vss', 'vss', 'nmos', l='360n', w='5.76u')
circuit.R('1', 'ib4', 'ib3', '27k')
circuit.R('0', 'ib2', 'ib1', '68k')

