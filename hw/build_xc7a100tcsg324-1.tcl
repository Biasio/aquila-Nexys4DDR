#*****************************************************************************************
# build_nexys.tcl: Vivado build script for Aquila SoC on Digilent Nexys A7-100T Rev A,B,C
#*****************************************************************************************

set ip_repo_src "."
set proj_name   "aquila_soc_nexys"
set proj_dir    "/tmp/${proj_name}"
set part_num    "xc7a100tcsg324-1"
set num_jobs    6

# Build inside /tmp
create_project -force $proj_name $proj_dir -part $part_num

# Persist synthesized IP checkpoints in a shared directory across rebuilds
file mkdir "./ip_cache"
config_ip_cache -use_cache_location [file normalize "./ip_cache"]

# Check and eventually create sources_1 fileset
if {[string equal [get_filesets -quiet sources_1] ""]} {
  create_fileset -srcset sources_1
}

# Copy and configure Aquila IP repository for Artix-7 (uses the 50 MHz Artix-7 OOC timing constraint)
file delete -force $proj_dir/ip_repo
file copy -force $ip_repo_src/ip_repo $proj_dir/
file rename -force $proj_dir/ip_repo/aquila/hdl/xdc/aquila_ooc_arty.xdc \
                   $proj_dir/ip_repo/aquila/hdl/xdc/aquila_ooc.xdc

# Register the fileset IPs in the ip repo paths
set obj [get_filesets sources_1]
set_property "ip_repo_paths" "[file normalize "$proj_dir/ip_repo"]" $obj
update_ip_catalog -rebuild

# Enables 128-bit cache lines & 16-bit DRAM bus width in aquila_config.vh
set_property verilog_define ARTY=true [get_filesets sources_1]

# Create the Aquila Block Design
proc create_block_design_aquila_soc { parentCell } {
  set design_name aquila_soc
  create_bd_design $design_name

  # Nexys A7-100T DDR2 MIG Configuration (MT47H64M16HR-25E, 650Mbps / 3077ps, DRAM Width 16 bits, AXI interface 128 bits wide)
  proc write_mig_file_nexys { str_mig_prj_filepath } {
    file mkdir [file dirname "$str_mig_prj_filepath"]
    set mig_prj_file [open $str_mig_prj_filepath w+]
    puts $mig_prj_file {<?xml version='1.0' encoding='UTF-8'?>}
    puts $mig_prj_file {<Project NoOfControllers="1" >}
    puts $mig_prj_file {    <ModuleName>aquila_soc_mig_7series_0_0</ModuleName>}
    puts $mig_prj_file {    <dci_inouts_inputs>1</dci_inouts_inputs>}
    puts $mig_prj_file {    <dci_inputs>1</dci_inputs>}
    puts $mig_prj_file {    <Debug_En>OFF</Debug_En>}
    puts $mig_prj_file {    <DataDepth_En>1024</DataDepth_En>}
    puts $mig_prj_file {    <LowPower_En>ON</LowPower_En>}
    puts $mig_prj_file {    <XADC_En>Enabled</XADC_En>}
    puts $mig_prj_file {    <TargetFPGA>xc7a100t-csg324/-1</TargetFPGA>}
    puts $mig_prj_file {    <Version>4.2</Version>}
    puts $mig_prj_file {    <SystemClock>No Buffer</SystemClock>}
    puts $mig_prj_file {    <ReferenceClock>No Buffer</ReferenceClock>}
    puts $mig_prj_file {    <SysResetPolarity>ACTIVE LOW</SysResetPolarity>}
    puts $mig_prj_file {    <BankSelectionFlag>FALSE</BankSelectionFlag>}
    puts $mig_prj_file {    <InternalVref>1</InternalVref>}
    puts $mig_prj_file {    <dci_hr_inouts_inputs>50 Ohms</dci_hr_inouts_inputs>}
    puts $mig_prj_file {    <dci_cascade>0</dci_cascade>}
    puts $mig_prj_file {    <Controller number="0" >}
    puts $mig_prj_file {        <MemoryDevice>DDR2_SDRAM/Components/MT47H64M16HR-25E</MemoryDevice>}
    puts $mig_prj_file {        <TimePeriod>3077</TimePeriod>}
    puts $mig_prj_file {        <VccAuxIO>1.8V</VccAuxIO>}
    puts $mig_prj_file {        <PHYRatio>4:1</PHYRatio>}
    puts $mig_prj_file {        <InputClkFreq>200</InputClkFreq>}
    puts $mig_prj_file {        <UIExtraClocks>0</UIExtraClocks>}
    puts $mig_prj_file {        <DataWidth>16</DataWidth>}
    puts $mig_prj_file {        <DeepMemory>1</DeepMemory>}
    puts $mig_prj_file {        <DataMask>1</DataMask>}
    puts $mig_prj_file {        <ECC>Disabled</ECC>}
    puts $mig_prj_file {        <Ordering>Normal</Ordering>}
    puts $mig_prj_file {        <CustomPart>FALSE</CustomPart>}
    puts $mig_prj_file {        <RowAddress>13</RowAddress>}
    puts $mig_prj_file {        <ColAddress>10</ColAddress>}
    puts $mig_prj_file {        <BankAddress>3</BankAddress>}
    puts $mig_prj_file {        <MemoryVoltage>1.8V</MemoryVoltage>}
    puts $mig_prj_file {        <UserMemoryAddressMap>BANK_ROW_COLUMN</UserMemoryAddressMap>}
    puts $mig_prj_file {        <PinSelection>}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="M4" SLEW="" name="ddr2_addr[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="P4" SLEW="" name="ddr2_addr[1]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="M6" SLEW="" name="ddr2_addr[2]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="T1" SLEW="" name="ddr2_addr[3]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="L3" SLEW="" name="ddr2_addr[4]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="P5" SLEW="" name="ddr2_addr[5]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="M2" SLEW="" name="ddr2_addr[6]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="N1" SLEW="" name="ddr2_addr[7]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="L4" SLEW="" name="ddr2_addr[8]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="N5" SLEW="" name="ddr2_addr[9]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="R2" SLEW="" name="ddr2_addr[10]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="K5" SLEW="" name="ddr2_addr[11]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="N6" SLEW="" name="ddr2_addr[12]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="P2" SLEW="" name="ddr2_ba[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="P3" SLEW="" name="ddr2_ba[1]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="R1" SLEW="" name="ddr2_ba[2]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="L1" SLEW="" name="ddr2_cas_n" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="DIFF_SSTL18_II" PADName="L5" SLEW="" name="ddr2_ck_n[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="DIFF_SSTL18_II" PADName="L6" SLEW="" name="ddr2_ck_p[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="M1" SLEW="" name="ddr2_cke[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="K6" SLEW="" name="ddr2_cs_n[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="T6" SLEW="" name="ddr2_dm[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="U1" SLEW="" name="ddr2_dm[1]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="R7" SLEW="" name="ddr2_dq[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="V6" SLEW="" name="ddr2_dq[1]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="R8" SLEW="" name="ddr2_dq[2]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="U7" SLEW="" name="ddr2_dq[3]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="V7" SLEW="" name="ddr2_dq[4]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="R6" SLEW="" name="ddr2_dq[5]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="U6" SLEW="" name="ddr2_dq[6]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="R5" SLEW="" name="ddr2_dq[7]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="T5" SLEW="" name="ddr2_dq[8]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="U3" SLEW="" name="ddr2_dq[9]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="V5" SLEW="" name="ddr2_dq[10]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="U4" SLEW="" name="ddr2_dq[11]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="V4" SLEW="" name="ddr2_dq[12]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="T4" SLEW="" name="ddr2_dq[13]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="V1" SLEW="" name="ddr2_dq[14]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="T3" SLEW="" name="ddr2_dq[15]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="DIFF_SSTL18_II" PADName="U9" SLEW="" name="ddr2_dqs_p[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="DIFF_SSTL18_II" PADName="V9" SLEW="" name="ddr2_dqs_n[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="DIFF_SSTL18_II" PADName="U2" SLEW="" name="ddr2_dqs_p[1]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="DIFF_SSTL18_II" PADName="V2" SLEW="" name="ddr2_dqs_n[1]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="M3" SLEW="" name="ddr2_odt[0]" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="N4" SLEW="" name="ddr2_ras_n" IN_TERM="" />}
    puts $mig_prj_file {            <Pin VCCAUX_IO="" IOSTANDARD="SSTL18_II" PADName="N2" SLEW="" name="ddr2_we_n" IN_TERM="" />}
    puts $mig_prj_file {        </PinSelection>}
    puts $mig_prj_file {        <TimingParameters>}
    puts $mig_prj_file {            <Parameters twtr="7.5" trrd="10" trefi="7.8" tfaw="45" trtp="7.5" tcke="3" trfc="127.5" trp="12.5" tras="40" trcd="15" />}
    puts $mig_prj_file {        </TimingParameters>}
    puts $mig_prj_file {        <mrBurstLength name="Burst Length" >8</mrBurstLength>}
    puts $mig_prj_file {        <mrBurstType name="Read Burst Type" >Sequential</mrBurstType>}
    puts $mig_prj_file {        <mrCasLatency name="CAS Latency" >5</mrCasLatency>}
    puts $mig_prj_file {        <mrMode name="Mode" >Normal</mrMode>}
    puts $mig_prj_file {        <mrDllReset name="DLL Reset" >No</mrDllReset>}
    puts $mig_prj_file {        <emrDllEnable name="DLL Enable" >Enable-Normal</emrDllEnable>}
    puts $mig_prj_file {        <emrOutputDriveStrength name="Output Driver Impedance Control" >Fullstrength</emrOutputDriveStrength>}
    puts $mig_prj_file {        <emrRTT name="RTT (nominal) - On Die Termination (ODT)" >50ohms</emrRTT>}
    puts $mig_prj_file {        <emrPosted name="Additive Latency (AL)" >0</emrPosted>}
    puts $mig_prj_file {        <emrOCD name="Write Leveling Enable" >Disabled</emrOCD>}
    puts $mig_prj_file {        <emrDQS name="TDQS enable" >Enabled</emrDQS>}
    puts $mig_prj_file {        <emrRDQS name="Qoff" >Output Buffer Enabled</emrRDQS>}
    puts $mig_prj_file {        <mr2PartialArraySelfRefresh name="Partial-Array Self Refresh" >Full Array</mr2PartialArraySelfRefresh>}
    puts $mig_prj_file {        <mr2CasWriteLatency name="CAS write latency" >4</mr2CasWriteLatency>}
    puts $mig_prj_file {        <mr2AutoSelfRefresh name="Auto Self Refresh" >Enabled</mr2AutoSelfRefresh>}
    puts $mig_prj_file {        <mr2SelfRefreshTempRange name="High Temparature Self Refresh Rate" >Normal</mr2SelfRefreshTempRange>}
    puts $mig_prj_file {        <PortInterface>AXI</PortInterface>}
    puts $mig_prj_file {        <AXIParameters>}
    puts $mig_prj_file {            <C0_C_RD_WR_ARB_ALGORITHM>RD_PRI_REG</C0_C_RD_WR_ARB_ALGORITHM>}
    puts $mig_prj_file {            <C0_S_AXI_ADDR_WIDTH>27</C0_S_AXI_ADDR_WIDTH>}
    puts $mig_prj_file {            <C0_S_AXI_DATA_WIDTH>128</C0_S_AXI_DATA_WIDTH>}
    puts $mig_prj_file {            <C0_S_AXI_ID_WIDTH>1</C0_S_AXI_ID_WIDTH>}
    puts $mig_prj_file {            <C0_S_AXI_SUPPORTS_NARROW_BURST>0</C0_S_AXI_SUPPORTS_NARROW_BURST>}
    puts $mig_prj_file {        </AXIParameters>}
    puts $mig_prj_file {    </Controller>}
    puts $mig_prj_file {</Project>}
    close $mig_prj_file
  }

  # Save the current location inside the Block Design hierarchy and then move the active working context to the root of the diagram
  set oldCurInst [current_bd_instance .]
  current_bd_instance [get_bd_cells /]

  # DDR2 MIG 7-Series IP
  set mig_7series_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:mig_7series mig_7series_0 ]
  set str_mig_folder [get_property IP_DIR [ get_ips [ get_property CONFIG.Component_Name $mig_7series_0 ] ] ]
  set str_mig_file_path ${str_mig_folder}/board.prj
  write_mig_file_nexys $str_mig_file_path
  set_property -dict [ list CONFIG.XML_INPUT_FILE {board.prj} ] $mig_7series_0

  # Connections from fpga logic signals to actual hardware ports on the Board Ports
	# Interface Ports (multi-wire)
  set ddr2_sdram [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:ddrx_rtl:1.0 ddr2_sdram ]
  set usb_uart   [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:uart_rtl:1.0 usb_uart ]
	# Stadard Ports (single wire)
  set sys_clock  [ create_bd_port -dir I -type clk -freq_hz 100000000 sys_clock ]
  set reset      [ create_bd_port -dir I -type rst reset ]
  set_property -dict [ list CONFIG.POLARITY {ACTIVE_LOW} ] $reset

  # Clocking Wizard Block Design: 100 MHz (Default sys clock), 200 MHz (Recommended DDR2 MIG refrence), 50 MHz (Aquila Core/Peripherals, suggested in the aquila manual)
  set clk_wiz_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz clk_wiz_0 ]
  set_property -dict [ list \
    CONFIG.PRIM_IN_FREQ {100.000} \
    CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {200.000} \
    CONFIG.CLKOUT2_USED {true} \
    CONFIG.CLKOUT2_REQUESTED_OUT_FREQ {50.000} \
    CONFIG.RESET_TYPE {ACTIVE_LOW} \
  ] $clk_wiz_0

  # Aquila Core Block Design: disable unwired AXI4 channels
  set aquila_0 [ create_bd_cell -type ip -vlnv xilinx.com:user:aquila aquila_0 ]
  set_property -dict [ list \
    CONFIG.C_M_DMEM_PORT_RUSER_WIDTH {0} \
    CONFIG.C_M_DMEM_PORT_WUSER_WIDTH {0} \
    CONFIG.C_M_IMEM_PORT_ARUSER_WIDTH {0} \
    CONFIG.C_M_IMEM_PORT_AWUSER_WIDTH {0} \
    CONFIG.C_M_IMEM_PORT_BUSER_WIDTH {0} \
    CONFIG.C_M_IMEM_PORT_RUSER_WIDTH {0} \
    CONFIG.C_M_IMEM_PORT_WUSER_WIDTH {0} \
  ] $aquila_0

  # AXI Peripheral Interconnect (lighter than SmartConnect, UART and DMA control registers)
  set axi_periph [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect axi_periph ]
	# Set Number of Master Interfaces to 1
  set_property -dict [ list CONFIG.NUM_MI {1} ] $axi_periph

  # AXI Memory SmartConnect (High throughput AXI router, USed for DRAM, BRAM, CPU and DMA datapaths)
  set axi_smc [ create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect axi_smc ]
  	# 2 Clock Domains (50 Mhz for the CPU and periph, 81.25MHz for DRAM)
	# 2 Master and Slave Interfaces
  set_property -dict [ list \
    CONFIG.NUM_CLKS {2} \
    CONFIG.NUM_SI {2} \
    CONFIG.NUM_MI {2} \
  ] $axi_smc

  # Shared On-Chip BRAM (64Kb)
  set axi_bram_ctrl_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_bram_ctrl axi_bram_ctrl_0 ]
  set_property -dict [ list CONFIG.SINGLE_PORT_BRAM {1} ] $axi_bram_ctrl_0
  set blk_mem_gen_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen blk_mem_gen_0 ]

  # Aquila UART (bootloader)
  set axi_uartlite_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_uartlite axi_uartlite_0 ]
  set_property -dict [ list CONFIG.C_BAUDRATE {115200} ] $axi_uartlite_0

  # Reset Controllers (50 MHz Aquila domain and 81.25 MHz DDR2 MIG domain)
  set rst_50M     [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset rst_50M ]
  set rst_mig_81M [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset rst_mig_81M ]

  # Block Design's Interface Connections
  connect_bd_intf_net [get_bd_intf_pins aquila_0/M_DEVICE_PORT] [get_bd_intf_pins axi_periph/S00_AXI]
  connect_bd_intf_net [get_bd_intf_pins aquila_0/M_IMEM_PORT]   [get_bd_intf_pins axi_smc/S00_AXI]
  connect_bd_intf_net [get_bd_intf_pins aquila_0/M_DMEM_PORT]   [get_bd_intf_pins axi_smc/S01_AXI]
  connect_bd_intf_net [get_bd_intf_pins axi_periph/M00_AXI]     [get_bd_intf_pins axi_uartlite_0/S_AXI]
  connect_bd_intf_net [get_bd_intf_pins axi_smc/M00_AXI]        [get_bd_intf_pins mig_7series_0/S_AXI]
  connect_bd_intf_net [get_bd_intf_pins axi_smc/M01_AXI]        [get_bd_intf_pins axi_bram_ctrl_0/S_AXI]
  connect_bd_intf_net [get_bd_intf_pins axi_bram_ctrl_0/BRAM_PORTA] [get_bd_intf_pins blk_mem_gen_0/BRAM_PORTA]
  connect_bd_intf_net [get_bd_intf_ports usb_uart]              [get_bd_intf_pins axi_uartlite_0/UART]
  connect_bd_intf_net [get_bd_intf_ports ddr2_sdram]            [get_bd_intf_pins mig_7series_0/DDR2]

  # Clock and Reset Net Connections
  connect_bd_net [get_bd_ports sys_clock] [get_bd_pins clk_wiz_0/clk_in1]
  connect_bd_net [get_bd_ports reset]     [get_bd_pins clk_wiz_0/resetn] [get_bd_pins mig_7series_0/sys_rst]

  # 200 MHz MIG sys_clk_i and clk_ref_i
  connect_bd_net [get_bd_pins clk_wiz_0/clk_out1] \
    [get_bd_pins mig_7series_0/sys_clk_i] \
    [get_bd_pins mig_7series_0/clk_ref_i]

  # MIG 81.25 MHz ui_clk with SmartConnect MIG clock and MIG reset controller
  connect_bd_net [get_bd_pins mig_7series_0/ui_clk] \
    [get_bd_pins axi_smc/aclk] \
    [get_bd_pins rst_mig_81M/slowest_sync_clk]

  # 50 MHz Aquila, Peripherals, BRAM, SmartConnect and CPU clock system
  connect_bd_net [get_bd_pins clk_wiz_0/clk_out2] \
    [get_bd_pins aquila_0/mem_aclk] \
    [get_bd_pins aquila_0/device_aclk] \
    [get_bd_pins axi_periph/ACLK] \
    [get_bd_pins axi_periph/S00_ACLK] \
    [get_bd_pins axi_periph/M00_ACLK] \
    [get_bd_pins axi_uartlite_0/s_axi_aclk] \
    [get_bd_pins axi_bram_ctrl_0/s_axi_aclk] \
    [get_bd_pins axi_smc/aclk1] \
    [get_bd_pins rst_50M/slowest_sync_clk]

  connect_bd_net [get_bd_pins mig_7series_0/mmcm_locked] \
    [get_bd_pins rst_50M/dcm_locked] \
    [get_bd_pins rst_mig_81M/dcm_locked]

  connect_bd_net [get_bd_pins mig_7series_0/ui_clk_sync_rst] \
    [get_bd_pins rst_50M/ext_reset_in] \
    [get_bd_pins rst_mig_81M/ext_reset_in]

  # 50 MHz synchronized resets
  connect_bd_net [get_bd_pins rst_50M/peripheral_aresetn] \
    [get_bd_pins aquila_0/mem_aresetn] \
    [get_bd_pins aquila_0/device_aresetn] \
    [get_bd_pins axi_periph/ARESETN] \
    [get_bd_pins axi_periph/S00_ARESETN] \
    [get_bd_pins axi_periph/M00_ARESETN] \
    [get_bd_pins axi_uartlite_0/s_axi_aresetn] \
    [get_bd_pins axi_bram_ctrl_0/s_axi_aresetn] \
    [get_bd_pins axi_smc/aresetn]

  # 81.25 MHz synchronized reset for DDR2 MIG
  connect_bd_net [get_bd_pins rst_mig_81M/peripheral_aresetn] \
    [get_bd_pins mig_7series_0/aresetn]

  # AXI Memory Map
  # 0x8000_0000: 128 MB DDR2 SDRAM
  assign_bd_address -offset 0x80000000 -range 0x08000000 -target_address_space [get_bd_addr_spaces aquila_0/M_DMEM_PORT] [get_bd_addr_segs mig_7series_0/memmap/memaddr] -force
  assign_bd_address -offset 0x80000000 -range 0x08000000 -target_address_space [get_bd_addr_spaces aquila_0/M_IMEM_PORT] [get_bd_addr_segs mig_7series_0/memmap/memaddr] -force
  # 0xA000_0000: 64 KB Shared BRAM
  assign_bd_address -offset 0xA0000000 -range 0x00010000 -target_address_space [get_bd_addr_spaces aquila_0/M_DMEM_PORT] [get_bd_addr_segs axi_bram_ctrl_0/S_AXI/Mem0] -force
  # 0xC000_0000: UARTLite
  assign_bd_address -offset 0xC0000000 -range 0x00010000 -target_address_space [get_bd_addr_spaces aquila_0/M_DEVICE_PORT] [get_bd_addr_segs axi_uartlite_0/S_AXI/Reg] -force

  current_bd_instance $oldCurInst
  validate_bd_design
  save_bd_design
  close_bd_design $design_name
}

create_block_design_aquila_soc ""




# Execution Guard. Only synthesize/generate bitstream if the tcl is run directly, and not if sourcing from another script.
if {[file normalize [info script]] eq [file normalize $::argv0]} {
	# Generate Nexys A7-100T Pin Constraints (.xdc)
	set str_xdc_folder "${proj_dir}/${proj_name}.srcs/constrs_1/new"
	file mkdir ${str_xdc_folder}
	set str_xdc_file_path "${str_xdc_folder}/aquila_soc_wrapper.xdc"
	set xdc_fh [open ${str_xdc_file_path} w+]
	puts $xdc_fh {## 100 MHz System Clock (Pin E3)}
	puts $xdc_fh {set_property -dict { PACKAGE_PIN E3    IOSTANDARD LVCMOS33 } [get_ports { sys_clock }];}
	puts $xdc_fh {create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { sys_clock }];}
	puts $xdc_fh {## CPU_RESETN Active-Low Button (Pin C12)}
	puts $xdc_fh {set_property -dict { PACKAGE_PIN C12   IOSTANDARD LVCMOS33 } [get_ports { reset }];}
	puts $xdc_fh {## USB-UART (FT2232HQ on C4 / D4)}
	puts $xdc_fh {set_property -dict { PACKAGE_PIN C4    IOSTANDARD LVCMOS33 } [get_ports { usb_uart_rxd }];}
	puts $xdc_fh {set_property -dict { PACKAGE_PIN D4    IOSTANDARD LVCMOS33 } [get_ports { usb_uart_txd }];}
	puts $xdc_fh {## Configuration & QSPI Flash Settings (Nexys A7-100T)}
	puts $xdc_fh {set_property CFGBVS VCCO [current_design]}
	puts $xdc_fh {set_property CONFIG_VOLTAGE 3.3 [current_design]}
	puts $xdc_fh {set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]}
	puts $xdc_fh {set_property CONFIG_MODE SPIx4 [current_design]}
	close $xdc_fh
	add_files -fileset constrs_1 ${str_xdc_file_path}

	# Create Top HDL Wrapper and Run Synthesis/Implementation/Bitstream
	make_wrapper -files [get_files ${proj_dir}/${proj_name}.srcs/sources_1/bd/aquila_soc/aquila_soc.bd] -top
	add_files -norecurse ${proj_dir}/${proj_name}.srcs/sources_1/bd/aquila_soc/hdl/aquila_soc_wrapper.v
	update_compile_order -fileset sources_1

	# Use runtime-optimized strategies
	set_property strategy Flow_RuntimeOptimized [get_runs synth_1]
	set_property strategy Flow_RuntimeOptimized [get_runs impl_1]

	set_param general.maxThreads 6
	launch_runs synth_1 -jobs $num_jobs
	wait_on_run synth_1

	# Reuse previous routed palcement if available
	file mkdir ./build_vivado
	set ref_dcp [file normalize "./build_vivado/ref_routed.dcp"]
	if {[file exists $ref_dcp]} {
	  set_property INCREMENTAL_CHECKPOINT $ref_dcp [get_runs impl_1]
	}

	launch_runs impl_1 -to_step write_bitstream -jobs $num_jobs
	wait_on_run impl_1

	# Export reports, incremental checkpoint, .bit, and .bin back to the shared folder
	set run_dir "${proj_dir}/${proj_name}.runs/impl_1"
	if {[file exists "${run_dir}/aquila_soc_wrapper_timing_summary_routed.rpt"]} {
	  file copy -force "${run_dir}/aquila_soc_wrapper_timing_summary_routed.rpt" "./build_vivado/timing_routed.rpt"
	}
	if {[file exists "${run_dir}/aquila_soc_wrapper_routed.dcp"]} {
	  file copy -force "${run_dir}/aquila_soc_wrapper_routed.dcp" "./build_vivado/ref_routed.dcp"
	}
	file copy -force "${run_dir}/aquila_soc_wrapper.bit" "./build_vivado/aquila_soc.bit"
	write_cfgmem -force -format bin -size 16 -interface SPIx4 \
	  -loadbit "up 0x0 ./build_vivado/aquila_soc.bit" \
	  -file "./build_vivado/aquila_soc.bin"
}
