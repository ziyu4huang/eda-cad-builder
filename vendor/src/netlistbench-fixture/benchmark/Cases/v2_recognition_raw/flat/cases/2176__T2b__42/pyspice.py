from PySpice.Spice.Netlist import Circuit

circuit = Circuit('2176')

circuit.M('0', 'vout1', 'vin1', 'net11', 'vss', 'nmos', l='250n', w='480n')
circuit.M('1', 'net13', 'vin2', 'net11', 'vss', 'nmos', l='500n', w='5.76u')
circuit.M('2', 'net11', 'vb1', 'vss', 'vss', 'nmos', l='1u', w='1.92u')
circuit.M('3', 'net13', 'net1002', 'net016', 'vdd', 'pmos', l='180n', w='1.92u')
circuit.M('4', 'vout1', 'net1002', 'net014', 'vdd', 'pmos', l='1u', w='7.68u')
circuit.M('5', 'net014', 'net13', 'vdd', 'vdd', 'pmos', l='180n', w='5.76u')
circuit.M('6', 'net016', 'net13', 'vdd', 'vdd', 'pmos', l='180n', w='5.76u')
circuit.M('7', 'net1002', 'net1007', 'vss', 'vss', 'nmos', l='250n', w='2.88u')
circuit.M('8', 'net8', 'net1002', 'vdd', 'vdd', 'pmos', l='500n', w='360n')
circuit.M('9', 'net1002', 'net1002', 'net8', 'vdd', 'pmos', l='180n', w='360n')
circuit.R('0', 'vdd', 'net1007', '1.2k')
circuit.M('10', 'net9', 'net1007', 'vss', 'vss', 'nmos', l='130n', w='3.84u')
circuit.M('11', 'net1007', 'net1007', 'vss', 'vss', 'nmos', l='360n', w='2.88u')
circuit.M('12', 'net9', 'net9', 'vdd', 'vdd', 'pmos', l='360n', w='2.88u')
circuit.M('13', 'net1007', 'net9', 'vdd', 'vdd', 'pmos', l='360n', w='480n')

