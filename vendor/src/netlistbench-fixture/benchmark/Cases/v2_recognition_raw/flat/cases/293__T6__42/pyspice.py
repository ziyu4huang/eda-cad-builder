from PySpice.Spice.Netlist import Circuit

circuit = Circuit('293')

circuit.M('5', 'vout1', 'vb1', 'ib1', 'vss', 'nmos', l='130n', w='720n')
circuit.M('4', 'vout2', 'vb1', 'ib2', 'vss', 'nmos', l='500n', w='3.84u')
circuit.R('2', 'vdd', 'vout1', '15k')
circuit.R('0', 'vdd', 'vout2', '180')
circuit.M('0', 'ib1', 'vin1', 'ib3', 'vdd', 'pmos', l='180n', w='360n')
circuit.M('2', 'ib2', 'vin2', 'ib3', 'vdd', 'pmos', l='1u', w='3.84u')

