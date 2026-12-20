from PySpice.Spice.Netlist import Circuit

circuit = Circuit('2758')

circuit.M('0', 'vout1', 'net17', 'vdd', 'vdd', 'pmos', l='1u', w='5.76u')
circuit.M('1', 'net17', 'net17', 'vdd', 'vdd', 'pmos', l='360n', w='1.44u')
circuit.M('2', 'net9', 'net12', 'net13', 'net22', 'pmos', l='250n', w='5.76u')
circuit.M('3', 'net15', 'vss', 'net13', 'net22', 'pmos', l='720n', w='1.92u')
circuit.M('4', 'net13', 'net1004', 'vdd', 'vdd', 'pmos', l='1u', w='960n')
circuit.M('5', 'vout1', 'net9', 'vss', 'vss', 'nmos', l='720n', w='1.44u')
circuit.M('6', 'net17', 'net15', 'vss', 'vss', 'nmos', l='130n', w='960n')
circuit.M('7', 'net9', 'net9', 'vss', 'vss', 'nmos', l='360n', w='7.68u')
circuit.M('8', 'net15', 'net15', 'vss', 'vss', 'nmos', l='500n', w='1.92u')
circuit.M('9', 'net1004', 'net1007', 'vss', 'vss', 'nmos', l='250n', w='960n')
circuit.M('10', 'net1004', 'net1004', 'vdd', 'vdd', 'pmos', l='500n', w='720n')
circuit.R('0', 'vdd', 'net1007', '47k')
circuit.M('11', 'net1007', 'net1007', 'vss', 'vss', 'nmos', l='1u', w='480n')
circuit.M('12', 'vin1', 'vclk1', 'net11', 'vss', 'nmos', l='180n', w='1.92u')
circuit.M('13', 'net11', 'vclk2', 'net12', 'vss', 'nmos', l='130n', w='720n')
circuit.C('0', 'net12', 'vout1', '2p')
circuit.C('1', 'net11', 'vss', '50f')

