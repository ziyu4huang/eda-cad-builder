from PySpice.Spice.Netlist import Circuit

circuit = Circuit('495')

circuit.C('1', 'vlo1', 'vrf1', '2p')
circuit.C('0', 'vout1', 'vlo1', '100f')
circuit.C('2', 'vout2', 'vlo2', '100f')
circuit.C('3', 'vlo2', 'vrf1', '10f')
circuit.R('1', 'vout2', 'vss', '27k')
circuit.R('0', 'vout1', 'vss', '56k')
circuit.M('1', 'vout2', 'vlo2', 'vrf1', 'vss', 'nmos', l='180n', w='2.88u')
circuit.M('0', 'vout1', 'vlo1', 'vrf1', 'vss', 'nmos', l='250n', w='5.76u')

