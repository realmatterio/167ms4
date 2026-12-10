<?xml version="1.0" encoding="UTF-8"?>
<Project>
    <Project_Created_Time>2023-04-09 16:50:40</Project_Created_Time>
    <TD_Version>4.6.96021</TD_Version>
    <UCode>00001010</UCode>
    <Name>led_test</Name>
    <HardWare>
        <Family>EF2</Family>
        <Device>EF2L15LG100B</Device>
    </HardWare>
    <Source_Files>
        <Verilog>
            <File>../user_source/hdl_source/design_top_wrapper.v</File>
            <File>../user_source/hdl_source/gf2_matvec.v</File>
            <File>../user_source/hdl_source/lfsr_ref.v</File>
            <File>../user_source/hdl_source/dmrsg_core.v</File>
            <File>al_ip/OSC_DIV.v</File>
            <File>al_ip/osc.v</File>
        </Verilog>
        <ADC_FILE>../user_source/constraint_source/test_led.adc</ADC_FILE>
        <SDC_FILE>../user_source/constraint_source/test_led.sdc</SDC_FILE>
    </Source_Files>
    <TOP_MODULE>
        <LABEL/>
        <MODULE>design_top_wrapper</MODULE>
        <CREATEINDEX>user</CREATEINDEX>
    </TOP_MODULE>
    <Device_Settings>
        <EF2L15LG100B>
            <programn>gpio</programn>
        </EF2L15LG100B>
    </Device_Settings>
    <Project_Settings>
        <Step_Last_Change>2026-12-10 03:40:14</Step_Last_Change>
        <Current_Step>20</Current_Step>
        <Step_Status>false</Step_Status>
    </Project_Settings>
</Project>
