prompt --application/set_environment
set define off verify off feedback off
whenever sqlerror exit sql.sqlcode rollback
--------------------------------------------------------------------------------
--
-- Oracle APEX Export File
--   Plug-in:       Pars Loader
--   Internal Name: COM.PARTAK.PARS_LOADER
--   Type:          DYNAMIC ACTION
--   Version:       1.1.0
--   Vendor:        Partak
--   APEX Release:  24.2
--
--------------------------------------------------------------------------------
begin
wwv_flow_imp.import_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.20'
,p_default_workspace_id=>420353527566572059
,p_default_application_id=>126
,p_default_id_offset=>0
,p_default_owner=>'PARTAK'
);
end;
/
prompt --application/shared_components/plugins/dynamic_action/com_partak_pars_loader
begin
wwv_flow_imp_shared.create_plugin(
 p_id=>wwv_flow_imp.id(934200100100000001)
,p_plugin_type=>'DYNAMIC ACTION'
,p_name=>'COM.PARTAK.PARS_LOADER'
,p_display_name=>'Pars Loader'
,p_category=>'STYLE'
,p_plsql_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'function to_non_neg_int (',
'    p_value   in varchar2,',
'    p_default in pls_integer',
') return pls_integer',
'is',
'    l_num number;',
'begin',
'    if trim(p_value) is null then',
'        return p_default;',
'    end if;',
'    l_num := trunc(to_number(trim(p_value)));',
'    return greatest(l_num, 0);',
'exception',
'    when others then',
'        return p_default;',
'end to_non_neg_int;',
'',
'function resolve_app_icon return varchar2',
'is',
'    l_file_name varchar2(4000);',
'begin',
'    select file_name',
'      into l_file_name',
'      from (',
'          select file_name',
'            from apex_application_static_files',
'           where application_id = apex_application.g_flow_id',
'             and lower(file_name) in (',
'                 ''icons/app-icon-512.png'',',
'                 ''icons/app-icon-256.png'',',
'                 ''icons/app-icon-192.png'',',
'                 ''icons/app-icon-144.png''',
'             )',
'           order by case lower(file_name)',
'                        when ''icons/app-icon-512.png'' then 1',
'                        when ''icons/app-icon-256.png'' then 2',
'                        when ''icons/app-icon-192.png'' then 3',
'                        else 4',
'                    end',
'      )',
'     where rownum = 1;',
'',
'    return apex_plugin_util.replace_substitutions(''#APP_FILES#'' || l_file_name);',
'exception',
'    when no_data_found then',
'        return null;',
'    when others then',
'        return null;',
'end resolve_app_icon;',
'',
'function resolve_app_logo return varchar2',
'is',
'    l_logo_type varchar2(255);',
'    l_logo      varchar2(4000);',
'begin',
'    select logo_type,',
'           logo',
'      into l_logo_type,',
'           l_logo',
'      from apex_applications',
'     where application_id = apex_application.g_flow_id;',
'',
'    if upper(nvl(l_logo_type, ''TEXT'')) like ''%IMAGE%'' and l_logo is not null then',
'        if lower(substr(l_logo, 1, 6)) = ''image:'' then',
'            l_logo := substr(l_logo, 7);',
'        end if;',
'        return apex_plugin_util.replace_substitutions(trim(l_logo));',
'    end if;',
'',
'    return null;',
'exception',
'    when others then',
'        return null;',
'end resolve_app_logo;',
'',
'function resolve_graphic (',
'    p_mode       in varchar2,',
'    p_custom_url in varchar2',
') return varchar2',
'is',
'    l_mode varchar2(30) := lower(nvl(trim(p_mode), ''icon''));',
'begin',
'    if l_mode = ''icon'' then',
'        return resolve_app_icon;',
'    elsif l_mode = ''logo'' then',
'        return resolve_app_logo;',
'    elsif l_mode = ''custom'' then',
'        if trim(p_custom_url) is not null then',
'            return apex_plugin_util.replace_substitutions(trim(p_custom_url));',
'        end if;',
'        return null;',
'    end if;',
'',
'    return null;',
'end resolve_graphic;',
'',
'function render_pars_loader (',
'    p_dynamic_action in apex_plugin.t_dynamic_action,',
'    p_plugin         in apex_plugin.t_plugin',
') return apex_plugin.t_dynamic_action_render_result',
'is',
'    c_default_ignored constant varchar2(200) := ''PRINT,DOWNLOAD,EXPORT,CSV,PDF,XLS,XLSX,EXCEL,REPORT'';',
'',
'    l_result          apex_plugin.t_dynamic_action_render_result;',
'    l_config_mode     varchar2(30)   := lower(nvl(p_plugin.attribute_01, ''simple''));',
'    l_style           varchar2(30)   := lower(nvl(p_plugin.attribute_02, ''orbit''));',
'    l_theme           varchar2(30)   := lower(nvl(p_plugin.attribute_03, ''auto''));',
'    l_primary_color   varchar2(100)  := trim(p_plugin.attribute_04);',
'    l_surface_cfg     varchar2(300)  := trim(p_plugin.attribute_05);',
'    l_graphic_mode    varchar2(30)   := lower(nvl(p_plugin.attribute_06, ''icon''));',
'    l_graphic_url     varchar2(4000) := resolve_graphic(l_graphic_mode, p_plugin.attribute_07);',
'    l_title           varchar2(1000) := p_plugin.attribute_08;',
'    l_subtitle        varchar2(1000) := p_plugin.attribute_09;',
'    l_triggers        varchar2(40);',
'    l_modal_mode      varchar2(30);',
'    l_show_delay      pls_integer;',
'    l_failsafe_sec    pls_integer;',
'    l_ignored_reqs    varchar2(4000);',
'    l_ui_mode         varchar2(40);',
'    l_override_raw    varchar2(4000) := trim(p_dynamic_action.attribute_12);',
'    l_override_url    varchar2(4000);',
'    l_config_json     clob;',
'begin',
'    if l_config_mode = ''advanced'' then',
'        l_triggers     := lower(nvl(p_plugin.attribute_10, ''submit_nav''));',
'        l_modal_mode   := lower(nvl(p_plugin.attribute_11, ''disable''));',
'        l_show_delay   := to_non_neg_int(p_plugin.attribute_12, 150);',
'        l_failsafe_sec := to_non_neg_int(p_plugin.attribute_13, 25);',
'        l_ignored_reqs := nvl(p_plugin.attribute_14, c_default_ignored);',
'        l_ui_mode      := lower(nvl(p_plugin.attribute_15, ''hide_spinner_blur''));',
'    else',
'        l_triggers     := ''submit_nav'';',
'        l_modal_mode   := ''disable'';',
'        l_show_delay   := 150;',
'        l_failsafe_sec := 25;',
'        l_ignored_reqs := c_default_ignored;',
'        l_ui_mode      := ''hide_spinner_blur'';',
'    end if;',
'',
'    if l_override_raw is not null then',
'        if lower(l_override_raw) = ''icon'' then',
'            l_override_url := nvl(resolve_app_icon, ''__ICON__'');',
'        elsif lower(l_override_raw) = ''logo'' then',
'            l_override_url := nvl(resolve_app_logo, ''__LOGO__'');',
'        elsif lower(l_override_raw) = ''none'' then',
'            l_override_url := ''__NONE__'';',
'        else',
'            l_override_url := apex_plugin_util.replace_substitutions(l_override_raw);',
'        end if;',
'    end if;',
'',
'    apex_css.add_file (',
'        p_name      => ''pars-loader'',',
'        p_directory => p_plugin.file_prefix',
'    );',
'',
'    apex_javascript.add_library (',
'        p_name                  => ''pars-loader'',',
'        p_directory             => p_plugin.file_prefix,',
'        p_version               => null,',
'        p_check_to_add_minified => false,',
'        p_skip_extension        => false,',
'        p_key                   => ''COM_PARTAK_PARS_LOADER_JS''',
'    );',
'',
'    apex_json.initialize_clob_output;',
'    apex_json.open_object;',
'    apex_json.write(''style'',           l_style);',
'    apex_json.write(''theme'',           l_theme);',
'    apex_json.write(''primaryColor'',    l_primary_color);',
'    apex_json.write(''customSurface'',   l_surface_cfg);',
'    apex_json.write(''graphicSource'',   l_graphic_mode);',
'    apex_json.write(''graphicUrl'',      l_graphic_url);',
'    apex_json.write(''title'',           l_title);',
'    apex_json.write(''subtitle'',        l_subtitle);',
'    apex_json.write(''triggers'',        l_triggers);',
'    apex_json.write(''modalMode'',       l_modal_mode);',
'    apex_json.write(''showDelay'',       l_show_delay);',
'    apex_json.write(''failSafeSeconds'', l_failsafe_sec);',
'    apex_json.write(''ignoreRequests'',  l_ignored_reqs);',
'    apex_json.write(''hideApexSpinner'', l_ui_mode <> ''keep_spinner_blur'');',
'    apex_json.write(''blurBackdrop'',    l_ui_mode in (''hide_spinner_blur'', ''keep_spinner_blur''));',
'    apex_json.write(''lightBackdrop'',   l_ui_mode = ''minimal_no_blur'');',
'    apex_json.close_object;',
'',
'    l_config_json := apex_json.get_clob_output;',
'    apex_json.free_output;',
'',
'    apex_javascript.add_onload_code (',
'        p_code => ''if (window.ParsLoader) { window.ParsLoader.configure('' || dbms_lob.substr(l_config_json, 32000, 1) || ''); }'',',
'        p_key  => ''COM_PARTAK_PARS_LOADER_CFG''',
'    );',
'',
'    l_result.javascript_function := ''ParsLoader.daHandler'';',
'    l_result.attribute_01        := upper(nvl(p_dynamic_action.attribute_01, ''INIT''));',
'    l_result.attribute_02        := lower(nvl(p_dynamic_action.attribute_02, ''inherit''));',
'    l_result.attribute_03        := lower(nvl(p_dynamic_action.attribute_03, ''inherit''));',
'    l_result.attribute_04        := lower(nvl(p_dynamic_action.attribute_04, ''inherit''));',
'    l_result.attribute_05        := p_dynamic_action.attribute_05;',
'    l_result.attribute_06        := p_dynamic_action.attribute_06;',
'    l_result.attribute_07        := p_dynamic_action.attribute_07;',
'    l_result.attribute_08        := p_dynamic_action.attribute_08;',
'    l_result.attribute_09        := nvl(p_dynamic_action.attribute_09, ''1400'');',
'    l_result.attribute_10        := p_dynamic_action.attribute_10;',
'    l_result.attribute_11        := lower(nvl(p_dynamic_action.attribute_11, ''region''));',
'    l_result.attribute_12        := l_override_url;',
'',
'    return l_result;',
'end render_pars_loader;'))
,p_api_version=>2
,p_render_function=>'render_pars_loader'
,p_substitute_attributes=>true
,p_subscribe_plugin_settings=>true
,p_help_text=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<p><strong>Pars Loader</strong> provides a configurable loading indicator for Oracle APEX 24.2 applications. It supports both zero-config global setup and granular per-page, per-region, or JavaScript control.</p>',
'<h4>Quick Start</h4>',
'<ol>',
'  <li>Create a <strong>Page Load</strong> Dynamic Action on <strong>Page 0 (Global Page)</strong>, choose <strong>Pars Loader [Plug-in]</strong>, and leave <em>Action</em> set to <code>Initialize / Configure Page</code>.</li>',
'  <li>For the <strong>Login Page</strong> (since Page 0 does not run on public login pages), add the same Dynamic Action on the Login Page with <em>Page Trigger Override</em> set to <code>Page Submit Only</code> and <em>Show Delay Override</em> set to <code>0</code>.</li>',
'  <li>Adjust global defaults in <strong>Shared Components &gt; Component Settings &gt; Pars Loader</strong>.</li>',
'</ol>',
'<h4>CSS Utility Classes</h4>',
'<ul>',
'  <li><code>js-no-loader</code> (or <code>data-no-loader</code>): Prevents the automatic loader on specific buttons, links, or containers.</li>',
'  <li><code>js-pars-loader</code>: Adds a local scoped overlay to a region during <code>apexbeforerefresh</code> / <code>apexafterrefresh</code>.</li>',
'  <li><code>js-pars-loader-global</code>: Triggers the fullscreen loader when the marked region refreshes.</li>',
'</ul>',
'<h4>JavaScript API</h4>',
'<pre>ParsLoader.show({',
'  title: ''Saving records...'',',
'  subtitle: ''Please wait'',',
'  messages: [''Validating input...'', ''Updating database...'', ''Finalizing...''],',
'  interval: 1400',
'});',
'ParsLoader.update(''Almost done...'', ''Preparing output'');',
'ParsLoader.hide();',
'',
'// Promise / apex.server.process wrapper',
'ParsLoader.wrap(',
'  apex.server.process(''PROCESS_ORDER'', { x01: apex.item(''P10_ID'').getValue() }),',
'  { title: ''Processing order...'' }',
').then(function (data) {',
'  console.log(data);',
'});',
'',
'// Local region overlay',
'ParsLoader.showRegion(''ORDERS_IR'', { title: ''Refreshing...'' });',
'ParsLoader.hideRegion(''ORDERS_IR'');</pre>'))
,p_version_identifier=>'1.1.0'
,p_plugin_comment=>'Pars Loader Dynamic Action Plug-in by Partak for Oracle APEX 24.2'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001001)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>1
,p_display_sequence=>10
,p_prompt=>'Configuration Mode'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'simple'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_help_text=>'<p>Choose <strong>Simple</strong> to use balanced defaults (Page Submit + Navigation, disabled in modals, 150ms delay, 25s fail-safe). Switch to <strong>Advanced</strong> to expose trigger scope, modal handling, AJAX, delay, fail-safe, and backdrop settings.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001002)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001001)
,p_display_sequence=>10
,p_display_value=>'Simple (Default)'
,p_return_value=>'simple'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001003)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001001)
,p_display_sequence=>20
,p_display_value=>'Advanced'
,p_return_value=>'advanced'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001010)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>2
,p_display_sequence=>20
,p_prompt=>'Loader Style'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'orbit'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_help_text=>'<p>Visual presentation preset. <code>Slim Top Progress Bar</code> runs at the top edge without blocking user clicks. Can be overridden per page or per Dynamic Action.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001011)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001010)
,p_display_sequence=>10
,p_display_value=>'Orbit Ring & Graphic'
,p_return_value=>'orbit'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001012)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001010)
,p_display_sequence=>20
,p_display_value=>'Pulse & Progress Bar'
,p_return_value=>'pulse'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001013)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001010)
,p_display_sequence=>30
,p_display_value=>'Minimal Ring Spinner'
,p_return_value=>'spinner'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001014)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001010)
,p_display_sequence=>40
,p_display_value=>'Wave Dots'
,p_return_value=>'dots'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001015)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001010)
,p_display_sequence=>50
,p_display_value=>'Slim Top Progress Bar (Non-Blocking)'
,p_return_value=>'topbar'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001020)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>3
,p_display_sequence=>30
,p_prompt=>'Color Theme'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'auto'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_help_text=>'<p><strong>Auto</strong> detects light or dark page background and reads Universal Theme / Theme Roller accent variables. Select <strong>Custom</strong> to define your own brand colors.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001021)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001020)
,p_display_sequence=>10
,p_display_value=>'Auto (Match APEX Theme)'
,p_return_value=>'auto'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001022)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001020)
,p_display_sequence=>20
,p_display_value=>'Light'
,p_return_value=>'light'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001023)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001020)
,p_display_sequence=>30
,p_display_value=>'Dark'
,p_return_value=>'dark'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001024)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001020)
,p_display_sequence=>40
,p_display_value=>'Custom'
,p_return_value=>'custom'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001030)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>4
,p_display_sequence=>40
,p_prompt=>'Custom Primary Color'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_default_value=>'#2563eb'
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100001020)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'custom'
,p_help_text=>'<p>CSS color for the primary ring and progress indicator. Example: <code>#2563eb</code> or <code>#FBC561</code>.</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001035)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>5
,p_display_sequence=>50
,p_prompt=>'Custom Surface & Palette'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_default_value=>'auto'
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100001020)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'custom'
,p_help_text=>'<p>Enter <code>auto</code>, <code>light</code>, or <code>dark</code> for standard card surfaces. For full palette control, enter comma-separated values: <code>Secondary, CardStart, CardEnd, Text</code>.<br>Example: <code>#5CC4AB, #242c42, #161c2d, #ffffff</code></p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001040)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>6
,p_display_sequence=>60
,p_prompt=>'Brand Graphic'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'icon'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_help_text=>'<p>Controls the image rendered in the center of the loader:</p><ul><li><strong>Application Icon</strong>: Uses the square app icon (<code>#APP_FILES#icons/app-icon-*.png</code>).</li><li><strong>Application Logo</strong>: Uses the logo defined under <em>Shared Components &gt; User Interface &gt; Logo</em>.</li><li><strong>Custom URL</strong>: Uses a workspace or application file path.</li><li><strong>None</strong>: Displays animation only.</li></ul>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001041)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001040)
,p_display_sequence=>10
,p_display_value=>'Application Icon'
,p_return_value=>'icon'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001042)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001040)
,p_display_sequence=>20
,p_display_value=>'Application Logo'
,p_return_value=>'logo'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001043)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001040)
,p_display_sequence=>30
,p_display_value=>'Custom URL (#WORKSPACE_FILES# / #APP_FILES#)'
,p_return_value=>'custom'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001044)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001040)
,p_display_sequence=>40
,p_display_value=>'None (Animation Only)'
,p_return_value=>'none'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001045)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>7
,p_display_sequence=>70
,p_prompt=>'Custom Graphic URL'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100001040)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'custom'
,p_help_text=>'<p>Supports APEX substitution strings.<br>Examples: <code>#WORKSPACE_FILES#logo-app.png</code> or <code>#APP_FILES#icons/app-icon-512.png</code></p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001050)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>8
,p_display_sequence=>80
,p_prompt=>'Default Title'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_default_value=>to_char(unistr('\062F\0631 \062D\0627\0644 \067E\0631\062F\0627\0632\0634...'))
,p_is_translatable=>true
,p_help_text=>'<p>Primary status heading shown when no custom title is provided by a page or Dynamic Action.</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001055)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>9
,p_display_sequence=>90
,p_prompt=>'Default Subtitle'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_default_value=>to_char(unistr('\0644\0637\0641\0627\064B \0686\0646\062F \0644\062D\0638\0647 \0634\06A9\06CC\0628\0627 \0628\0627\0634\06CC\062F'))
,p_is_translatable=>true
,p_help_text=>'<p>Optional secondary line displayed under the title. Leave blank to hide.</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001060)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>10
,p_display_sequence=>100
,p_prompt=>'Auto Activation Scope'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'submit_nav'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100001001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'advanced'
,p_help_text=>'<p>Defines which application events automatically display the loader. Individual pages can override this via <em>Page Trigger Override</em>, and individual regions can opt in via <code>Attach to Region(s)</code> or class <code>js-pars-loader</code>.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001061)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001060)
,p_display_sequence=>10
,p_display_value=>'Page Submit + Navigation'
,p_return_value=>'submit_nav'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001062)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001060)
,p_display_sequence=>20
,p_display_value=>'Page Submit Only'
,p_return_value=>'submit_only'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001063)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001060)
,p_display_sequence=>30
,p_display_value=>'All (Submit + Navigation + AJAX)'
,p_return_value=>'all'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001064)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001060)
,p_display_sequence=>40
,p_display_value=>'Page Submit + AJAX'
,p_return_value=>'submit_ajax'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001065)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001060)
,p_display_sequence=>50
,p_display_value=>'Manual Only (DA / JavaScript API)'
,p_return_value=>'manual'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001070)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>11
,p_display_sequence=>110
,p_prompt=>'Modal & Drawer Behavior'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'disable'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100001001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'advanced'
,p_help_text=>'<p>Controls automatic loader behavior inside APEX Modal Dialog and Drawer pages. Choose <strong>Show Fullscreen on Parent Page</strong> to delegate the overlay to the top window, or <strong>Disable in Modals</strong> to keep dialogs uncluttered.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001071)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001070)
,p_display_sequence=>10
,p_display_value=>'Disable in Modals'
,p_return_value=>'disable'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001072)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001070)
,p_display_sequence=>20
,p_display_value=>'Show Fullscreen on Parent Page'
,p_return_value=>'parent'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001073)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001070)
,p_display_sequence=>30
,p_display_value=>'Show Compact Inside Modal'
,p_return_value=>'inside'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001080)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>12
,p_display_sequence=>120
,p_prompt=>'Show Delay (ms)'
,p_attribute_type=>'INTEGER'
,p_is_required=>false
,p_default_value=>'150'
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100001001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'advanced'
,p_help_text=>'<p>Wait threshold in milliseconds before displaying the loader on automatic triggers. Prevents flicker on fast responses. Set <code>0</code> for immediate display.</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001085)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>13
,p_display_sequence=>130
,p_prompt=>'Fail-Safe Timeout (Seconds)'
,p_attribute_type=>'INTEGER'
,p_is_required=>false
,p_default_value=>'25'
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100001001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'advanced'
,p_help_text=>'<p>Automatically dismisses the loader if an operation hangs longer than this duration and enables <code>Esc</code> key dismissal. Set <code>0</code> to disable.</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001090)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>14
,p_display_sequence=>140
,p_prompt=>'Ignored Requests'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_default_value=>'PRINT,DOWNLOAD,EXPORT,CSV,PDF,XLS,XLSX,EXCEL,REPORT'
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100001001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'advanced'
,p_help_text=>'<p>Comma-separated request names or URL keywords (case-insensitive) that skip automatic loader activation, such as file downloads or BI Publisher reports.</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100001095)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'APPLICATION'
,p_attribute_sequence=>15
,p_display_sequence=>150
,p_prompt=>'Spinner & Backdrop'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'hide_spinner_blur'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100001001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'advanced'
,p_help_text=>'<p>Controls whether the built-in APEX <code>.u-Processing</code> spinner is suppressed and whether backdrop blur is applied.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001096)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001095)
,p_display_sequence=>10
,p_display_value=>'Hide APEX Spinner + Glass Blur'
,p_return_value=>'hide_spinner_blur'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001097)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001095)
,p_display_sequence=>20
,p_display_value=>'Hide APEX Spinner + Solid Backdrop'
,p_return_value=>'hide_spinner_plain'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001098)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001095)
,p_display_sequence=>30
,p_display_value=>'Hide APEX Spinner + Light Subtle Backdrop'
,p_return_value=>'minimal_no_blur'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100001099)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100001095)
,p_display_sequence=>40
,p_display_value=>'Keep APEX Spinner + Glass Blur'
,p_return_value=>'keep_spinner_blur'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002001)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>1
,p_display_sequence=>10
,p_prompt=>'Action'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'INIT'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_help_text=>'<p>Select the operation to perform:</p><ul><li><strong>Initialize / Configure Page</strong>: Place on Page 0 or Login Page (Page Load) to register assets and optional page-level overrides.</li><li><strong>Show / Update / Hide Loader</strong>: Manual control inside button or AJAX Dynamic Actions.</li><li><strong>Attach to Region(s)</strong>: Automatically shows a loader during region refresh events.</li></ul>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002002)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_display_sequence=>10
,p_display_value=>'Initialize / Configure Page'
,p_return_value=>'INIT'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002003)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_display_sequence=>20
,p_display_value=>'Show Loader'
,p_return_value=>'SHOW'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002004)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_display_sequence=>30
,p_display_value=>'Update Text'
,p_return_value=>'UPDATE'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002005)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_display_sequence=>40
,p_display_value=>'Hide Loader'
,p_return_value=>'HIDE'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002006)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_display_sequence=>50
,p_display_value=>'Attach to Region(s)'
,p_return_value=>'ATTACH_REGION'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002010)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>2
,p_display_sequence=>20
,p_prompt=>'Page Trigger Override'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'inherit'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'INIT'
,p_help_text=>'<p>Overrides the application-level activation scope on this page only. Example: select <code>Page Submit Only</code> on Page 9999 (Login Page), or <code>Manual Only</code> on a custom AJAX dashboard.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002011)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002010)
,p_display_sequence=>10
,p_display_value=>'Inherit from Component Settings'
,p_return_value=>'inherit'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002012)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002010)
,p_display_sequence=>20
,p_display_value=>'Page Submit + Navigation'
,p_return_value=>'submit_nav'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002013)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002010)
,p_display_sequence=>30
,p_display_value=>'Page Submit Only'
,p_return_value=>'submit_only'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002014)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002010)
,p_display_sequence=>40
,p_display_value=>'All (Submit + Navigation + AJAX)'
,p_return_value=>'all'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002015)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002010)
,p_display_sequence=>50
,p_display_value=>'Page Submit + AJAX'
,p_return_value=>'submit_ajax'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002016)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002010)
,p_display_sequence=>60
,p_display_value=>'Manual Only (Disable Auto on This Page)'
,p_return_value=>'manual'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002020)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>3
,p_display_sequence=>30
,p_prompt=>'Style Override'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'inherit'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'IN_LIST'
,p_depending_on_expression=>'INIT,SHOW,ATTACH_REGION'
,p_help_text=>'<p>Optionally use a different animation style for this page, action, or region.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002021)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002020)
,p_display_sequence=>10
,p_display_value=>'Inherit from Component Settings'
,p_return_value=>'inherit'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002022)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002020)
,p_display_sequence=>20
,p_display_value=>'Orbit Ring & Graphic'
,p_return_value=>'orbit'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002023)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002020)
,p_display_sequence=>30
,p_display_value=>'Pulse & Progress Bar'
,p_return_value=>'pulse'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002024)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002020)
,p_display_sequence=>40
,p_display_value=>'Minimal Ring Spinner'
,p_return_value=>'spinner'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002025)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002020)
,p_display_sequence=>50
,p_display_value=>'Wave Dots'
,p_return_value=>'dots'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002026)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002020)
,p_display_sequence=>60
,p_display_value=>'Slim Top Progress Bar'
,p_return_value=>'topbar'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002030)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>4
,p_display_sequence=>40
,p_prompt=>'Modal Behavior Override'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'inherit'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'EQUALS'
,p_depending_on_expression=>'INIT'
,p_help_text=>'<p>Overrides global modal behavior on this specific dialog page.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002031)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002030)
,p_display_sequence=>10
,p_display_value=>'Inherit from Component Settings'
,p_return_value=>'inherit'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002032)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002030)
,p_display_sequence=>20
,p_display_value=>'Disable in This Modal'
,p_return_value=>'disable'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002033)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002030)
,p_display_sequence=>30
,p_display_value=>'Show Fullscreen on Parent Page'
,p_return_value=>'parent'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002034)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002030)
,p_display_sequence=>40
,p_display_value=>'Show Compact Inside Modal'
,p_return_value=>'inside'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002040)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>5
,p_display_sequence=>50
,p_prompt=>'Show Delay Override (ms)'
,p_attribute_type=>'INTEGER'
,p_is_required=>false
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'IN_LIST'
,p_depending_on_expression=>'INIT,SHOW'
,p_help_text=>'<p>Leave blank to inherit. Enter <code>0</code> for immediate display (useful on Login pages or long-running actions).</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002050)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>6
,p_display_sequence=>60
,p_prompt=>'Custom Title'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_is_translatable=>true
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'IN_LIST'
,p_depending_on_expression=>'INIT,SHOW,UPDATE,ATTACH_REGION'
,p_help_text=>'<p>Overrides the default status title. Example: <code>Signing in...</code> or <code>Generating report...</code></p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002055)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>7
,p_display_sequence=>70
,p_prompt=>'Custom Subtitle'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_is_translatable=>true
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'IN_LIST'
,p_depending_on_expression=>'INIT,SHOW,UPDATE,ATTACH_REGION'
,p_help_text=>'<p>Optional secondary message shown below the title.</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002060)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>8
,p_display_sequence=>80
,p_prompt=>'Staged Messages'
,p_attribute_type=>'TEXTAREA'
,p_is_required=>false
,p_is_translatable=>true
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'IN_LIST'
,p_depending_on_expression=>'INIT,SHOW'
,p_help_text=>'<p>Enter one status message per line to cycle through during longer operations.<br>Example:<br><code>Verifying credentials...</code><br><code>Loading workspace...</code></p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002065)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>9
,p_display_sequence=>90
,p_prompt=>'Stage Interval (ms)'
,p_attribute_type=>'INTEGER'
,p_is_required=>false
,p_default_value=>'1400'
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'IN_LIST'
,p_depending_on_expression=>'INIT,SHOW'
,p_help_text=>'<p>Delay in milliseconds between consecutive lines defined in <em>Staged Messages</em>.</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002070)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>10
,p_display_sequence=>100
,p_prompt=>'Target Region Static ID(s)'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'IN_LIST'
,p_depending_on_expression=>'INIT,SHOW,HIDE,ATTACH_REGION'
,p_help_text=>'<p>Comma-separated Region Static IDs (or CSS selectors). Example: <code>EMP_IG, SUMMARY_CARDS</code>. Required for <em>Attach to Region(s)</em>; optional for <em>Initialize</em>, <em>Show</em>, and <em>Hide</em>.</p>'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002075)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>11
,p_display_sequence=>110
,p_prompt=>'Region Display Mode'
,p_attribute_type=>'SELECT LIST'
,p_is_required=>true
,p_default_value=>'region'
,p_is_translatable=>false
,p_lov_type=>'STATIC'
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'IN_LIST'
,p_depending_on_expression=>'SHOW,ATTACH_REGION'
,p_help_text=>'<p>Choose whether the loader covers only the target region or the entire viewport.</p>'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002076)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002075)
,p_display_sequence=>10
,p_display_value=>'Inside Target Region (Local Overlay)'
,p_return_value=>'region'
);
wwv_flow_imp_shared.create_plugin_attr_value(
 p_id=>wwv_flow_imp.id(934200100100002077)
,p_plugin_attribute_id=>wwv_flow_imp.id(934200100100002075)
,p_display_sequence=>20
,p_display_value=>'Fullscreen Global Overlay'
,p_return_value=>'global'
);
wwv_flow_imp_shared.create_plugin_attribute(
 p_id=>wwv_flow_imp.id(934200100100002080)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>12
,p_display_sequence=>120
,p_prompt=>'Brand Graphic Override'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_is_translatable=>false
,p_depending_on_attribute_id=>wwv_flow_imp.id(934200100100002001)
,p_depending_on_has_to_exist=>true
,p_depending_on_condition_type=>'IN_LIST'
,p_depending_on_expression=>'INIT,SHOW,ATTACH_REGION'
,p_help_text=>'<p>Leave blank to inherit from Component Settings. Enter <code>icon</code>, <code>logo</code>, <code>none</code>, or an image URL such as <code>#WORKSPACE_FILES#logo-app.png</code>.</p>'
);
end;
/
begin
wwv_flow_imp.g_varchar2_table := wwv_flow_imp.empty_varchar2_table;
wwv_flow_imp.g_varchar2_table(1):='3A726F6F74207B0A20202D2D706C2D62672D313A20236666666666663B0A20202D2D706C2D62672D323A20236634663766633B0A20202D2D706C2D616363656E742D313A20233235363365623B0A20202D2D706C2D616363656E742D323A202336306135';
wwv_flow_imp.g_varchar2_table(2):='66613B0A20202D2D706C2D746578743A20233136323033323B0A20202D2D706C2D6D757465643A20233561363737613B0A20202D2D706C2D626F726465723A20726762612831352C2032332C2034322C20302E3039293B0A20202D2D706C2D6261636B64';
wwv_flow_imp.g_varchar2_table(3):='726F703A20726762612831352C2032332C2034322C20302E3336293B0A20202D2D706C2D636F72652D62673A20236638666166643B0A20202D2D706C2D736861646F773A203020323470782036307078202D3130707820726762612831352C2032332C20';
wwv_flow_imp.g_varchar2_table(4):='34322C20302E3232292C2030203470782031367078202D34707820726762612831352C2032332C2034322C20302E3038293B0A20202D2D706C2D666F6E743A20766172282D2D75742D626173652D666F6E742D66616D696C792C202256617A69726D6174';
wwv_flow_imp.g_varchar2_table(5):='6E222C20224952414E53616E7358222C20225365676F65205549222C205461686F6D612C2073616E732D7365726966293B0A20202D2D706C2D7A3A2039393939393B0A7D0A0A23706172732D6C6F616465725B646174612D737572666163653D226C6967';
wwv_flow_imp.g_varchar2_table(6):='6874225D2C0A2E706C2D726567696F6E2D6F7665726C61795B646174612D737572666163653D226C69676874225D207B0A20202D2D706C2D62672D313A20236666666666663B0A20202D2D706C2D62672D323A20236635663866643B0A20202D2D706C2D';
wwv_flow_imp.g_varchar2_table(7):='746578743A20233136323033323B0A20202D2D706C2D6D757465643A20233630366438303B0A20202D2D706C2D626F726465723A20726762612831352C2032332C2034322C20302E3039293B0A20202D2D706C2D6261636B64726F703A20726762612831';
wwv_flow_imp.g_varchar2_table(8):='352C2032332C2034322C20302E3334293B0A20202D2D706C2D636F72652D62673A20236638666166643B0A20202D2D706C2D736861646F773A203020323470782036307078202D3130707820726762612831352C2032332C2034322C20302E3232292C20';
wwv_flow_imp.g_varchar2_table(9):='30203470782031367078202D34707820726762612831352C2032332C2034322C20302E3038293B0A7D0A0A23706172732D6C6F616465725B646174612D737572666163653D226461726B225D2C0A2E706C2D726567696F6E2D6F7665726C61795B646174';
wwv_flow_imp.g_varchar2_table(10):='612D737572666163653D226461726B225D207B0A20202D2D706C2D62672D313A20233234326334323B0A20202D2D706C2D62672D323A20233136316332643B0A20202D2D706C2D746578743A20236638666166633B0A20202D2D706C2D6D757465643A20';
wwv_flow_imp.g_varchar2_table(11):='72676261283230332C203231332C203232352C20302E3738293B0A20202D2D706C2D626F726465723A2072676261283235352C203235352C203235352C20302E3133293B0A20202D2D706C2D6261636B64726F703A207267626128392C2031332C203234';
wwv_flow_imp.g_varchar2_table(12):='2C20302E3636293B0A20202D2D706C2D636F72652D62673A206C696E6561722D6772616469656E74283134356465672C2072676261283235352C203235352C203235352C20302E3130292C207267626128302C20302C20302C20302E323229293B0A2020';
wwv_flow_imp.g_varchar2_table(13):='2D2D706C2D736861646F773A203020323870782037307078207267626128342C20382C2031382C20302E3536292C20696E73657420302031707820302072676261283235352C203235352C203235352C20302E3132293B0A7D0A0A23706172732D6C6F61';
wwv_flow_imp.g_varchar2_table(14):='6465722E706C2D6E6F2D626C75722C0A2E706C2D726567696F6E2D6F7665726C61792E706C2D6E6F2D626C7572207B0A20206261636B64726F702D66696C7465723A206E6F6E652021696D706F7274616E743B0A20202D7765626B69742D6261636B6472';
wwv_flow_imp.g_varchar2_table(15):='6F702D66696C7465723A206E6F6E652021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465722E706C2D6C696768742D6261636B64726F702C0A2E706C2D726567696F6E2D6F7665726C61792E706C2D6C696768742D6261636B64726F7020';
wwv_flow_imp.g_varchar2_table(16):='7B0A20202D2D706C2D6261636B64726F703A20726762612831352C2032332C2034322C20302E3136293B0A7D0A0A626F64792E706C2D686964652D617065782D7370696E6E6572202E752D50726F63657373696E672C0A626F64792E706C2D686964652D';
wwv_flow_imp.g_varchar2_table(17):='617065782D7370696E6E6572202E752D50726F63657373696E672D7370696E6E6572207B0A2020646973706C61793A206E6F6E652021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572207B0A2020706F736974696F6E3A206669786564';
wwv_flow_imp.g_varchar2_table(18):='2021696D706F7274616E743B0A2020696E7365743A20302021696D706F7274616E743B0A20207A2D696E6465783A20766172282D2D706C2D7A292021696D706F7274616E743B0A2020646973706C61793A20666C65782021696D706F7274616E743B0A20';
wwv_flow_imp.g_varchar2_table(19):='20616C69676E2D6974656D733A2063656E7465722021696D706F7274616E743B0A20206A7573746966792D636F6E74656E743A2063656E7465722021696D706F7274616E743B0A202070616464696E673A20323070782021696D706F7274616E743B0A20';
wwv_flow_imp.g_varchar2_table(20):='206D617267696E3A20302021696D706F7274616E743B0A20206261636B67726F756E643A20766172282D2D706C2D6261636B64726F70292021696D706F7274616E743B0A20206261636B64726F702D66696C7465723A20626C7572283570782920736174';
wwv_flow_imp.g_varchar2_table(21):='75726174652831313525292021696D706F7274616E743B0A20202D7765626B69742D6261636B64726F702D66696C7465723A20626C757228357078292073617475726174652831313525292021696D706F7274616E743B0A20206F7061636974793A2030';
wwv_flow_imp.g_varchar2_table(22):='3B0A20207669736962696C6974793A2068696464656E3B0A2020706F696E7465722D6576656E74733A206E6F6E653B0A2020646972656374696F6E3A2072746C2021696D706F7274616E743B0A2020666F6E742D66616D696C793A20766172282D2D706C';
wwv_flow_imp.g_varchar2_table(23):='2D666F6E74292021696D706F7274616E743B0A20207472616E736974696F6E3A206F70616369747920302E327320656173652C207669736962696C69747920302E327320656173652021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572';
wwv_flow_imp.g_varchar2_table(24):='2E69732D6C74722C0A2E706C2D726567696F6E2D6F7665726C61792E69732D6C7472207B0A2020646972656374696F6E3A206C74722021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465722E69732D616374697665207B0A20206F706163';
wwv_flow_imp.g_varchar2_table(25):='6974793A20312021696D706F7274616E743B0A20207669736962696C6974793A2076697369626C652021696D706F7274616E743B0A2020706F696E7465722D6576656E74733A20616C6C2021696D706F7274616E743B0A7D0A0A23706172732D6C6F6164';
wwv_flow_imp.g_varchar2_table(26):='6572202A2C0A2E706C2D726567696F6E2D6F7665726C6179202A207B0A2020626F782D73697A696E673A20626F726465722D626F782021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465725B646174612D7374796C653D22746F70626172';
wwv_flow_imp.g_varchar2_table(27):='225D207B0A2020696E7365743A20302030206175746F20302021696D706F7274616E743B0A20206865696768743A206175746F2021696D706F7274616E743B0A202070616464696E673A20302021696D706F7274616E743B0A20206261636B67726F756E';
wwv_flow_imp.g_varchar2_table(28):='643A207472616E73706172656E742021696D706F7274616E743B0A20206261636B64726F702D66696C7465723A206E6F6E652021696D706F7274616E743B0A20202D7765626B69742D6261636B64726F702D66696C7465723A206E6F6E652021696D706F';
wwv_flow_imp.g_varchar2_table(29):='7274616E743B0A2020706F696E7465722D6576656E74733A206E6F6E652021696D706F7274616E743B0A2020616C69676E2D6974656D733A20666C65782D73746172742021696D706F7274616E743B0A20206A7573746966792D636F6E74656E743A2063';
wwv_flow_imp.g_varchar2_table(30):='656E7465722021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465725B646174612D7374796C653D22746F70626172225D2E69732D616374697665207B0A2020706F696E7465722D6576656E74733A206E6F6E652021696D706F7274616E74';
wwv_flow_imp.g_varchar2_table(31):='3B0A7D0A0A23706172732D6C6F616465725B646174612D7374796C653D22746F70626172225D202E706C2D63617264207B0A2020646973706C61793A206E6F6E652021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D746F';
wwv_flow_imp.g_varchar2_table(32):='706261722D747261636B207B0A2020646973706C61793A206E6F6E653B0A2020706F736974696F6E3A2066697865642021696D706F7274616E743B0A2020746F703A20302021696D706F7274616E743B0A20206C6566743A20302021696D706F7274616E';
wwv_flow_imp.g_varchar2_table(33):='743B0A202072696768743A20302021696D706F7274616E743B0A20206865696768743A20332E3570782021696D706F7274616E743B0A202070616464696E673A20302021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E';
wwv_flow_imp.g_varchar2_table(34):='743B0A20206261636B67726F756E643A20636F6C6F722D6D697828696E20737267622C20766172282D2D706C2D616363656E742D3129203136252C207472616E73706172656E74292021696D706F7274616E743B0A20206F766572666C6F773A20686964';
wwv_flow_imp.g_varchar2_table(35):='64656E2021696D706F7274616E743B0A20207A2D696E6465783A20766172282D2D706C2D7A292021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465725B646174612D7374796C653D22746F70626172225D202E706C2D746F706261722D74';
wwv_flow_imp.g_varchar2_table(36):='7261636B207B0A2020646973706C61793A20626C6F636B2021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D746F706261722D747261636B3A3A6166746572207B0A2020636F6E74656E743A2022223B0A2020706F736974';
wwv_flow_imp.g_varchar2_table(37):='696F6E3A206162736F6C7574652021696D706F7274616E743B0A2020746F703A20302021696D706F7274616E743B0A2020626F74746F6D3A20302021696D706F7274616E743B0A202077696474683A203430252021696D706F7274616E743B0A2020626F';
wwv_flow_imp.g_varchar2_table(38):='726465722D7261646975733A2039393970782021696D706F7274616E743B0A20206261636B67726F756E643A206C696E6561722D6772616469656E742839306465672C20766172282D2D706C2D616363656E742D32292C20766172282D2D706C2D616363';
wwv_flow_imp.g_varchar2_table(39):='656E742D31292C20766172282D2D706C2D616363656E742D3229292021696D706F7274616E743B0A2020626F782D736861646F773A20302030203132707820636F6C6F722D6D697828696E20737267622C20766172282D2D706C2D616363656E742D3129';
wwv_flow_imp.g_varchar2_table(40):='203438252C207472616E73706172656E74292021696D706F7274616E743B0A2020616E696D6174696F6E3A20706C426172537765657020312E3135732063756269632D62657A69657228302E342C20302C20302E322C20312920696E66696E6974653B0A';
end;
/
begin
wwv_flow_imp.g_varchar2_table(41):='7D0A0A23706172732D6C6F616465722E69732D6C7472202E706C2D746F706261722D747261636B3A3A6166746572207B0A2020616E696D6174696F6E2D6E616D653A20706C42617253776565704C54523B0A7D0A0A23706172732D6C6F61646572202E70';
wwv_flow_imp.g_varchar2_table(42):='6C2D746F706261722D70696C6C207B0A2020646973706C61793A206E6F6E653B0A20206D617267696E3A20313470782030203020302021696D706F7274616E743B0A202070616464696E673A2037707820313670782021696D706F7274616E743B0A2020';
wwv_flow_imp.g_varchar2_table(43):='626F726465722D7261646975733A2039393970782021696D706F7274616E743B0A20206261636B67726F756E643A20766172282D2D706C2D62672D31292021696D706F7274616E743B0A2020636F6C6F723A20766172282D2D706C2D7465787429202169';
wwv_flow_imp.g_varchar2_table(44):='6D706F7274616E743B0A2020626F726465723A2031707820736F6C696420766172282D2D706C2D626F72646572292021696D706F7274616E743B0A2020626F782D736861646F773A203020387078203234707820726762612831352C2032332C2034322C';
wwv_flow_imp.g_varchar2_table(45):='20302E3134292021696D706F7274616E743B0A2020666F6E742D73697A653A20313270782021696D706F7274616E743B0A2020666F6E742D7765696768743A203730302021696D706F7274616E743B0A2020616C69676E2D6974656D733A2063656E7465';
wwv_flow_imp.g_varchar2_table(46):='722021696D706F7274616E743B0A20206761703A203870782021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465725B646174612D7374796C653D22746F70626172225D2E6861732D746F706261722D6C6162656C202E706C2D746F706261';
wwv_flow_imp.g_varchar2_table(47):='722D70696C6C207B0A2020646973706C61793A20696E6C696E652D666C65782021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D746F706261722D646F74207B0A202077696474683A203770782021696D706F7274616E74';
wwv_flow_imp.g_varchar2_table(48):='3B0A20206865696768743A203770782021696D706F7274616E743B0A2020626F726465722D7261646975733A203530252021696D706F7274616E743B0A20206261636B67726F756E643A20766172282D2D706C2D616363656E742D31292021696D706F72';
wwv_flow_imp.g_varchar2_table(49):='74616E743B0A2020616E696D6174696F6E3A20706C50756C7365446F7420312E317320656173652D696E2D6F757420696E66696E6974653B0A7D0A0A23706172732D6C6F61646572202E706C2D636172642C0A2E706C2D726567696F6E2D6F7665726C61';
wwv_flow_imp.g_varchar2_table(50):='79202E706C2D63617264207B0A2020706F736974696F6E3A2072656C61746976652021696D706F7274616E743B0A202077696474683A20313030252021696D706F7274616E743B0A20206D61782D77696474683A2032393670782021696D706F7274616E';
wwv_flow_imp.g_varchar2_table(51):='743B0A20206D61782D6865696768743A20393276682021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E743B0A202070616464696E673A20333270782032367078203236707820323670782021696D706F7274616E743B';
wwv_flow_imp.g_varchar2_table(52):='0A2020626F726465722D7261646975733A20323270782021696D706F7274616E743B0A20206261636B67726F756E643A206C696E6561722D6772616469656E74283136356465672C20766172282D2D706C2D62672D31292030252C20766172282D2D706C';
wwv_flow_imp.g_varchar2_table(53):='2D62672D32292031303025292021696D706F7274616E743B0A2020626F726465723A2031707820736F6C696420766172282D2D706C2D626F72646572292021696D706F7274616E743B0A2020626F782D736861646F773A20766172282D2D706C2D736861';
wwv_flow_imp.g_varchar2_table(54):='646F77292021696D706F7274616E743B0A2020646973706C61793A20666C65782021696D706F7274616E743B0A2020666C65782D646972656374696F6E3A20636F6C756D6E2021696D706F7274616E743B0A2020616C69676E2D6974656D733A2063656E';
wwv_flow_imp.g_varchar2_table(55):='7465722021696D706F7274616E743B0A20206A7573746966792D636F6E74656E743A2063656E7465722021696D706F7274616E743B0A2020746578742D616C69676E3A2063656E7465722021696D706F7274616E743B0A20206F766572666C6F773A2068';
wwv_flow_imp.g_varchar2_table(56):='696464656E2021696D706F7274616E743B0A20207472616E73666F726D3A207472616E736C617465592838707829207363616C6528302E3936293B0A20207472616E736974696F6E3A207472616E73666F726D20302E3234732063756269632D62657A69';
wwv_flow_imp.g_varchar2_table(57):='657228302E322C20302E382C20302E322C2031292021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465722E69732D616374697665202E706C2D636172642C0A2E706C2D726567696F6E2D6F7665726C61792E69732D616374697665202E70';
wwv_flow_imp.g_varchar2_table(58):='6C2D63617264207B0A20207472616E73666F726D3A207472616E736C61746559283029207363616C652831293B0A7D0A0A23706172732D6C6F616465722E69732D636F6D70616374202E706C2D636172642C0A2E706C2D726567696F6E2D6F7665726C61';
wwv_flow_imp.g_varchar2_table(59):='792E69732D636F6D70616374202E706C2D63617264207B0A20206D61782D77696474683A2032343870782021696D706F7274616E743B0A202070616464696E673A20323270782032307078203230707820323070782021696D706F7274616E743B0A2020';
wwv_flow_imp.g_varchar2_table(60):='626F726465722D7261646975733A20313870782021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D636172643A3A6265666F72652C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D636172643A3A6265666F72';
wwv_flow_imp.g_varchar2_table(61):='65207B0A2020636F6E74656E743A2022223B0A2020706F736974696F6E3A206162736F6C7574652021696D706F7274616E743B0A2020746F703A20302021696D706F7274616E743B0A20206C6566743A203230252021696D706F7274616E743B0A202072';
wwv_flow_imp.g_varchar2_table(62):='696768743A203230252021696D706F7274616E743B0A20206865696768743A203370782021696D706F7274616E743B0A2020626F726465722D7261646975733A2030203020367078203670782021696D706F7274616E743B0A20206261636B67726F756E';
wwv_flow_imp.g_varchar2_table(63):='643A206C696E6561722D6772616469656E742839306465672C207472616E73706172656E742C20766172282D2D706C2D616363656E742D32292C20766172282D2D706C2D616363656E742D31292C207472616E73706172656E74292021696D706F727461';
wwv_flow_imp.g_varchar2_table(64):='6E743B0A7D0A0A23706172732D6C6F61646572202E706C2D76697375616C2C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D76697375616C207B0A2020706F736974696F6E3A2072656C61746976652021696D706F7274616E743B0A20206D';
wwv_flow_imp.g_varchar2_table(65):='617267696E3A20302030203138707820302021696D706F7274616E743B0A202070616464696E673A20302021696D706F7274616E743B0A2020646973706C61793A20666C65782021696D706F7274616E743B0A2020616C69676E2D6974656D733A206365';
wwv_flow_imp.g_varchar2_table(66):='6E7465722021696D706F7274616E743B0A20206A7573746966792D636F6E74656E743A2063656E7465722021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465722E69732D636F6D70616374202E706C2D76697375616C2C0A2E706C2D7265';
wwv_flow_imp.g_varchar2_table(67):='67696F6E2D6F7665726C61792E69732D636F6D70616374202E706C2D76697375616C207B0A20206D617267696E3A20302030203134707820302021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D6F726269742C0A2E706C';
wwv_flow_imp.g_varchar2_table(68):='2D726567696F6E2D6F7665726C6179202E706C2D6F72626974207B0A2020706F736974696F6E3A2072656C61746976652021696D706F7274616E743B0A202077696474683A20383670782021696D706F7274616E743B0A20206865696768743A20383670';
wwv_flow_imp.g_varchar2_table(69):='782021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E743B0A202070616464696E673A20302021696D706F7274616E743B0A2020646973706C61793A20666C65782021696D706F7274616E743B0A2020616C69676E2D69';
wwv_flow_imp.g_varchar2_table(70):='74656D733A2063656E7465722021696D706F7274616E743B0A20206A7573746966792D636F6E74656E743A2063656E7465722021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465722E69732D636F6D70616374202E706C2D6F726269742C';
wwv_flow_imp.g_varchar2_table(71):='0A2E706C2D726567696F6E2D6F7665726C61792E69732D636F6D70616374202E706C2D6F72626974207B0A202077696474683A20363870782021696D706F7274616E743B0A20206865696768743A20363870782021696D706F7274616E743B0A7D0A0A23';
wwv_flow_imp.g_varchar2_table(72):='706172732D6C6F61646572202E706C2D6F726269743A3A6265666F72652C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D6F726269743A3A6265666F7265207B0A2020636F6E74656E743A2022223B0A2020706F736974696F6E3A20616273';
wwv_flow_imp.g_varchar2_table(73):='6F6C7574652021696D706F7274616E743B0A2020696E7365743A20302021696D706F7274616E743B0A2020626F726465722D7261646975733A203530252021696D706F7274616E743B0A2020626F726465723A2032707820736F6C696420636F6C6F722D';
wwv_flow_imp.g_varchar2_table(74):='6D697828696E20737267622C20766172282D2D706C2D616363656E742D3129203132252C207472616E73706172656E74292021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D72696E672C0A2E706C2D726567696F6E2D6F';
wwv_flow_imp.g_varchar2_table(75):='7665726C6179202E706C2D72696E67207B0A2020706F736974696F6E3A206162736F6C7574652021696D706F7274616E743B0A2020696E7365743A20302021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E743B0A2020';
wwv_flow_imp.g_varchar2_table(76):='70616464696E673A20302021696D706F7274616E743B0A2020626F726465722D7261646975733A203530252021696D706F7274616E743B0A2020626F726465723A20322E35707820736F6C6964207472616E73706172656E742021696D706F7274616E74';
wwv_flow_imp.g_varchar2_table(77):='3B0A2020626F726465722D746F702D636F6C6F723A20766172282D2D706C2D616363656E742D31292021696D706F7274616E743B0A2020626F726465722D72696768742D636F6C6F723A20636F6C6F722D6D697828696E20737267622C20766172282D2D';
wwv_flow_imp.g_varchar2_table(78):='706C2D616363656E742D3129203236252C207472616E73706172656E74292021696D706F7274616E743B0A2020616E696D6174696F6E3A20706C5370696E435720312E313573206C696E65617220696E66696E6974653B0A7D0A0A23706172732D6C6F61';
wwv_flow_imp.g_varchar2_table(79):='646572202E706C2D72696E672D2D696E6E65722C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D72696E672D2D696E6E6572207B0A2020696E7365743A203770782021696D706F7274616E743B0A2020626F726465722D77696474683A2032';
wwv_flow_imp.g_varchar2_table(80):='70782021696D706F7274616E743B0A2020626F726465722D746F702D636F6C6F723A207472616E73706172656E742021696D706F7274616E743B0A2020626F726465722D72696768742D636F6C6F723A207472616E73706172656E742021696D706F7274';
end;
/
begin
wwv_flow_imp.g_varchar2_table(81):='616E743B0A2020626F726465722D626F74746F6D2D636F6C6F723A20766172282D2D706C2D616363656E742D32292021696D706F7274616E743B0A2020626F726465722D6C6566742D636F6C6F723A20636F6C6F722D6D697828696E20737267622C2076';
wwv_flow_imp.g_varchar2_table(82):='6172282D2D706C2D616363656E742D3229203238252C207472616E73706172656E74292021696D706F7274616E743B0A2020616E696D6174696F6E3A20706C5370696E43435720312E373573206C696E65617220696E66696E6974653B0A7D0A0A237061';
wwv_flow_imp.g_varchar2_table(83):='72732D6C6F61646572202E706C2D636F72652C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D636F7265207B0A2020706F736974696F6E3A2072656C61746976652021696D706F7274616E743B0A202077696474683A20353470782021696D';
wwv_flow_imp.g_varchar2_table(84):='706F7274616E743B0A20206865696768743A20353470782021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E743B0A202070616464696E673A20313070782021696D706F7274616E743B0A2020626F726465722D726164';
wwv_flow_imp.g_varchar2_table(85):='6975733A203530252021696D706F7274616E743B0A20206261636B67726F756E643A20766172282D2D706C2D636F72652D6267292021696D706F7274616E743B0A2020626F726465723A2031707820736F6C696420636F6C6F722D6D697828696E207372';
wwv_flow_imp.g_varchar2_table(86):='67622C20766172282D2D706C2D616363656E742D3129203230252C20766172282D2D706C2D626F7264657229292021696D706F7274616E743B0A2020646973706C61793A20666C65782021696D706F7274616E743B0A2020616C69676E2D6974656D733A';
wwv_flow_imp.g_varchar2_table(87):='2063656E7465722021696D706F7274616E743B0A20206A7573746966792D636F6E74656E743A2063656E7465722021696D706F7274616E743B0A20206F766572666C6F773A2068696464656E2021696D706F7274616E743B0A2020626F782D736861646F';
wwv_flow_imp.g_varchar2_table(88):='773A203020367078203136707820726762612831352C2032332C2034322C20302E3038292021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465722E69732D636F6D70616374202E706C2D636F72652C0A2E706C2D726567696F6E2D6F7665';
wwv_flow_imp.g_varchar2_table(89):='726C61792E69732D636F6D70616374202E706C2D636F7265207B0A202077696474683A20343270782021696D706F7274616E743B0A20206865696768743A20343270782021696D706F7274616E743B0A202070616464696E673A203870782021696D706F';
wwv_flow_imp.g_varchar2_table(90):='7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D636F726520696D672C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D636F726520696D67207B0A202077696474683A20313030252021696D706F7274616E743B0A202068';
wwv_flow_imp.g_varchar2_table(91):='65696768743A20313030252021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E743B0A202070616464696E673A20302021696D706F7274616E743B0A20206F626A6563742D6669743A20636F6E7461696E2021696D706F';
wwv_flow_imp.g_varchar2_table(92):='7274616E743B0A2020646973706C61793A20626C6F636B2021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D636F72652D646F742C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D636F72652D646F74207B0A';
wwv_flow_imp.g_varchar2_table(93):='202077696474683A20313470782021696D706F7274616E743B0A20206865696768743A20313470782021696D706F7274616E743B0A2020626F726465722D7261646975733A203530252021696D706F7274616E743B0A20206261636B67726F756E643A20';
wwv_flow_imp.g_varchar2_table(94):='6C696E6561722D6772616469656E74283133356465672C20766172282D2D706C2D616363656E742D31292C20766172282D2D706C2D616363656E742D3229292021696D706F7274616E743B0A2020626F782D736861646F773A2030203020313470782063';
wwv_flow_imp.g_varchar2_table(95):='6F6C6F722D6D697828696E20737267622C20766172282D2D706C2D616363656E742D3129203435252C207472616E73706172656E74292021696D706F7274616E743B0A2020616E696D6174696F6E3A20706C50756C7365446F7420312E33732065617365';
wwv_flow_imp.g_varchar2_table(96):='2D696E2D6F757420696E66696E6974653B0A7D0A0A23706172732D6C6F61646572202E706C2D70756C73652D777261702C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D70756C73652D77726170207B0A2020706F736974696F6E3A207265';
wwv_flow_imp.g_varchar2_table(97):='6C61746976652021696D706F7274616E743B0A202077696474683A20383270782021696D706F7274616E743B0A20206865696768743A20383270782021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E743B0A20207061';
wwv_flow_imp.g_varchar2_table(98):='6464696E673A20302021696D706F7274616E743B0A2020646973706C61793A20666C65782021696D706F7274616E743B0A2020616C69676E2D6974656D733A2063656E7465722021696D706F7274616E743B0A20206A7573746966792D636F6E74656E74';
wwv_flow_imp.g_varchar2_table(99):='3A2063656E7465722021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D70756C73652D68616C6F2C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D70756C73652D68616C6F207B0A2020706F736974696F6E3A';
wwv_flow_imp.g_varchar2_table(100):='206162736F6C7574652021696D706F7274616E743B0A2020696E7365743A203470782021696D706F7274616E743B0A2020626F726465722D7261646975733A203530252021696D706F7274616E743B0A2020626F726465723A2032707820736F6C696420';
wwv_flow_imp.g_varchar2_table(101):='636F6C6F722D6D697828696E20737267622C20766172282D2D706C2D616363656E742D3129203435252C207472616E73706172656E74292021696D706F7274616E743B0A2020616E696D6174696F6E3A20706C536F6E617220312E363573206375626963';
wwv_flow_imp.g_varchar2_table(102):='2D62657A69657228302E322C20302E372C20302E332C20312920696E66696E6974653B0A7D0A0A23706172732D6C6F61646572202E706C2D70756C73652D68616C6F2D2D322C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D70756C73652D';
wwv_flow_imp.g_varchar2_table(103):='68616C6F2D2D32207B0A2020626F726465722D636F6C6F723A20636F6C6F722D6D697828696E20737267622C20766172282D2D706C2D616363656E742D3229203430252C207472616E73706172656E74292021696D706F7274616E743B0A2020616E696D';
wwv_flow_imp.g_varchar2_table(104):='6174696F6E2D64656C61793A20302E3735733B0A7D0A0A23706172732D6C6F61646572202E706C2D70756C73652D77726170202E706C2D636F72652C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D70756C73652D77726170202E706C2D63';
wwv_flow_imp.g_varchar2_table(105):='6F7265207B0A202077696474683A20353670782021696D706F7274616E743B0A20206865696768743A20353670782021696D706F7274616E743B0A202070616464696E673A20313070782021696D706F7274616E743B0A2020616E696D6174696F6E3A20';
wwv_flow_imp.g_varchar2_table(106):='706C4272656174686520312E36357320656173652D696E2D6F757420696E66696E6974653B0A7D0A0A23706172732D6C6F61646572202E706C2D7370696E6E65722D7376672C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D7370696E6E65';
wwv_flow_imp.g_varchar2_table(107):='722D737667207B0A202077696474683A20343870782021696D706F7274616E743B0A20206865696768743A20343870782021696D706F7274616E743B0A2020646973706C61793A20626C6F636B2021696D706F7274616E743B0A2020616E696D6174696F';
wwv_flow_imp.g_varchar2_table(108):='6E3A20706C5370696E435720312E313573206C696E65617220696E66696E6974653B0A7D0A0A23706172732D6C6F616465722E69732D636F6D70616374202E706C2D7370696E6E65722D7376672C0A2E706C2D726567696F6E2D6F7665726C61792E6973';
wwv_flow_imp.g_varchar2_table(109):='2D636F6D70616374202E706C2D7370696E6E65722D737667207B0A202077696474683A20333870782021696D706F7274616E743B0A20206865696768743A20333870782021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D';
wwv_flow_imp.g_varchar2_table(110):='7370696E6E65722D747261636B2C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D7370696E6E65722D747261636B207B0A202066696C6C3A206E6F6E652021696D706F7274616E743B0A20207374726F6B653A20636F6C6F722D6D69782869';
wwv_flow_imp.g_varchar2_table(111):='6E20737267622C20766172282D2D706C2D7465787429203132252C207472616E73706172656E74292021696D706F7274616E743B0A20207374726F6B652D77696474683A20332E352021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572';
wwv_flow_imp.g_varchar2_table(112):='202E706C2D7370696E6E65722D6172632C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D7370696E6E65722D617263207B0A202066696C6C3A206E6F6E652021696D706F7274616E743B0A20207374726F6B653A20766172282D2D706C2D61';
wwv_flow_imp.g_varchar2_table(113):='6363656E742D31292021696D706F7274616E743B0A20207374726F6B652D77696474683A20332E352021696D706F7274616E743B0A20207374726F6B652D6C696E656361703A20726F756E642021696D706F7274616E743B0A20207374726F6B652D6461';
wwv_flow_imp.g_varchar2_table(114):='736861727261793A2039302C203135303B0A20207374726F6B652D646173686F66667365743A20303B0A2020616E696D6174696F6E3A20706C4172634461736820312E34357320656173652D696E2D6F757420696E66696E6974653B0A7D0A0A23706172';
wwv_flow_imp.g_varchar2_table(115):='732D6C6F616465725B646174612D7374796C653D227370696E6E6572225D202E706C2D6261722C0A23706172732D6C6F616465725B646174612D7374796C653D22646F7473225D202E706C2D6261722C0A2E706C2D726567696F6E2D6F7665726C61795B';
wwv_flow_imp.g_varchar2_table(116):='646174612D7374796C653D227370696E6E6572225D202E706C2D6261722C0A2E706C2D726567696F6E2D6F7665726C61795B646174612D7374796C653D22646F7473225D202E706C2D626172207B0A2020646973706C61793A206E6F6E652021696D706F';
wwv_flow_imp.g_varchar2_table(117):='7274616E743B0A7D0A0A23706172732D6C6F616465725B646174612D7374796C653D227370696E6E6572225D202E706C2D7375622C0A23706172732D6C6F616465725B646174612D7374796C653D22646F7473225D202E706C2D7375622C0A2E706C2D72';
wwv_flow_imp.g_varchar2_table(118):='6567696F6E2D6F7665726C61795B646174612D7374796C653D227370696E6E6572225D202E706C2D7375622C0A2E706C2D726567696F6E2D6F7665726C61795B646174612D7374796C653D22646F7473225D202E706C2D737562207B0A20206D61726769';
wwv_flow_imp.g_varchar2_table(119):='6E2D626F74746F6D3A20302021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D646F74732D777261702C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D646F74732D77726170207B0A2020646973706C61793A';
wwv_flow_imp.g_varchar2_table(120):='20666C65782021696D706F7274616E743B0A2020666C65782D646972656374696F6E3A20636F6C756D6E2021696D706F7274616E743B0A2020616C69676E2D6974656D733A2063656E7465722021696D706F7274616E743B0A20206761703A2031347078';
end;
/
begin
wwv_flow_imp.g_varchar2_table(121):='2021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E743B0A202070616464696E673A20302021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D646F74732C0A2E706C2D726567696F6E2D6F';
wwv_flow_imp.g_varchar2_table(122):='7665726C6179202E706C2D646F7473207B0A2020646973706C61793A20696E6C696E652D666C65782021696D706F7274616E743B0A2020616C69676E2D6974656D733A2063656E7465722021696D706F7274616E743B0A20206761703A20387078202169';
wwv_flow_imp.g_varchar2_table(123):='6D706F7274616E743B0A20206865696768743A20323270782021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D646F7473207370616E2C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D646F7473207370616E';
wwv_flow_imp.g_varchar2_table(124):='207B0A202077696474683A203970782021696D706F7274616E743B0A20206865696768743A203970782021696D706F7274616E743B0A2020626F726465722D7261646975733A203530252021696D706F7274616E743B0A20206261636B67726F756E643A';
wwv_flow_imp.g_varchar2_table(125):='20766172282D2D706C2D616363656E742D31292021696D706F7274616E743B0A2020616E696D6174696F6E3A20706C446F745761766520312E327320656173652D696E2D6F757420696E66696E6974653B0A7D0A0A23706172732D6C6F61646572202E70';
wwv_flow_imp.g_varchar2_table(126):='6C2D646F7473207370616E3A6E74682D6368696C642832292C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D646F7473207370616E3A6E74682D6368696C64283229207B0A20206261636B67726F756E643A20636F6C6F722D6D697828696E';
wwv_flow_imp.g_varchar2_table(127):='20737267622C20766172282D2D706C2D616363656E742D3129203530252C20766172282D2D706C2D616363656E742D3229292021696D706F7274616E743B0A2020616E696D6174696F6E2D64656C61793A20302E3136733B0A7D0A0A23706172732D6C6F';
wwv_flow_imp.g_varchar2_table(128):='61646572202E706C2D646F7473207370616E3A6E74682D6368696C642833292C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D646F7473207370616E3A6E74682D6368696C64283329207B0A20206261636B67726F756E643A20766172282D';
wwv_flow_imp.g_varchar2_table(129):='2D706C2D616363656E742D32292021696D706F7274616E743B0A2020616E696D6174696F6E2D64656C61793A20302E3332733B0A7D0A0A23706172732D6C6F61646572202E706C2D7374617475732C0A2E706C2D726567696F6E2D6F7665726C6179202E';
wwv_flow_imp.g_varchar2_table(130):='706C2D737461747573207B0A20206D617267696E3A203020302036707820302021696D706F7274616E743B0A202070616464696E673A20302021696D706F7274616E743B0A2020666F6E742D73697A653A2031342E3570782021696D706F7274616E743B';
wwv_flow_imp.g_varchar2_table(131):='0A2020666F6E742D7765696768743A203730302021696D706F7274616E743B0A2020636F6C6F723A20766172282D2D706C2D74657874292021696D706F7274616E743B0A20206C696E652D6865696768743A20312E35352021696D706F7274616E743B0A';
wwv_flow_imp.g_varchar2_table(132):='20206C65747465722D73706163696E673A20302021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465722E69732D636F6D70616374202E706C2D7374617475732C0A2E706C2D726567696F6E2D6F7665726C61792E69732D636F6D70616374';
wwv_flow_imp.g_varchar2_table(133):='202E706C2D737461747573207B0A2020666F6E742D73697A653A20313370782021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D7375622C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D737562207B0A2020';
wwv_flow_imp.g_varchar2_table(134):='6D617267696E3A20302030203230707820302021696D706F7274616E743B0A202070616464696E673A20302021696D706F7274616E743B0A2020666F6E742D73697A653A20313270782021696D706F7274616E743B0A2020666F6E742D7765696768743A';
wwv_flow_imp.g_varchar2_table(135):='203530302021696D706F7274616E743B0A2020636F6C6F723A20766172282D2D706C2D6D75746564292021696D706F7274616E743B0A20206C696E652D6865696768743A20312E35352021696D706F7274616E743B0A7D0A0A23706172732D6C6F616465';
wwv_flow_imp.g_varchar2_table(136):='722E69732D636F6D70616374202E706C2D7375622C0A2E706C2D726567696F6E2D6F7665726C61792E69732D636F6D70616374202E706C2D737562207B0A20206D617267696E3A20302030203134707820302021696D706F7274616E743B0A2020666F6E';
wwv_flow_imp.g_varchar2_table(137):='742D73697A653A20313170782021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D6261722C0A2E706C2D726567696F6E2D6F7665726C6179202E706C2D626172207B0A2020706F736974696F6E3A2072656C617469766520';
wwv_flow_imp.g_varchar2_table(138):='21696D706F7274616E743B0A202077696474683A20313030252021696D706F7274616E743B0A20206865696768743A203470782021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E743B0A202070616464696E673A2030';
wwv_flow_imp.g_varchar2_table(139):='2021696D706F7274616E743B0A2020626F726465722D7261646975733A2039393970782021696D706F7274616E743B0A20206261636B67726F756E643A20636F6C6F722D6D697828696E20737267622C20766172282D2D706C2D7465787429203130252C';
wwv_flow_imp.g_varchar2_table(140):='207472616E73706172656E74292021696D706F7274616E743B0A20206F766572666C6F773A2068696464656E2021696D706F7274616E743B0A7D0A0A23706172732D6C6F61646572202E706C2D6261723A3A61667465722C0A2E706C2D726567696F6E2D';
wwv_flow_imp.g_varchar2_table(141):='6F7665726C6179202E706C2D6261723A3A6166746572207B0A2020636F6E74656E743A2022223B0A2020706F736974696F6E3A206162736F6C7574652021696D706F7274616E743B0A2020746F703A20302021696D706F7274616E743B0A2020626F7474';
wwv_flow_imp.g_varchar2_table(142):='6F6D3A20302021696D706F7274616E743B0A202077696474683A203432252021696D706F7274616E743B0A2020626F726465722D7261646975733A2039393970782021696D706F7274616E743B0A20206261636B67726F756E643A206C696E6561722D67';
wwv_flow_imp.g_varchar2_table(143):='72616469656E742839306465672C20766172282D2D706C2D616363656E742D32292C20766172282D2D706C2D616363656E742D3129292021696D706F7274616E743B0A2020616E696D6174696F6E3A20706C426172537765657020312E32357320637562';
wwv_flow_imp.g_varchar2_table(144):='69632D62657A69657228302E342C20302C20302E322C20312920696E66696E6974653B0A7D0A0A23706172732D6C6F616465722E69732D6C7472202E706C2D6261723A3A61667465722C0A2E706C2D726567696F6E2D6F7665726C61792E69732D6C7472';
wwv_flow_imp.g_varchar2_table(145):='202E706C2D6261723A3A6166746572207B0A2020616E696D6174696F6E2D6E616D653A20706C42617253776565704C54523B0A7D0A0A23706172732D6C6F61646572202E706C2D6573632D68696E742C0A2E706C2D726567696F6E2D6F7665726C617920';
wwv_flow_imp.g_varchar2_table(146):='2E706C2D6573632D68696E74207B0A20206D617267696E3A20302021696D706F7274616E743B0A202070616464696E673A20302021696D706F7274616E743B0A2020666F6E742D73697A653A2031302E3570782021696D706F7274616E743B0A2020636F';
wwv_flow_imp.g_varchar2_table(147):='6C6F723A20766172282D2D706C2D6D75746564292021696D706F7274616E743B0A20206F7061636974793A20303B0A20206D61782D6865696768743A20302021696D706F7274616E743B0A20206F766572666C6F773A2068696464656E2021696D706F72';
wwv_flow_imp.g_varchar2_table(148):='74616E743B0A20207472616E736974696F6E3A206F70616369747920302E32357320656173652C206D61782D68656967687420302E32357320656173652C206D617267696E2D746F7020302E32357320656173652021696D706F7274616E743B0A7D0A0A';
wwv_flow_imp.g_varchar2_table(149):='23706172732D6C6F616465722E73686F772D6573632D68696E74202E706C2D6573632D68696E74207B0A20206D617267696E2D746F703A20313270782021696D706F7274616E743B0A20206F7061636974793A20302E38352021696D706F7274616E743B';
wwv_flow_imp.g_varchar2_table(150):='0A20206D61782D6865696768743A20323470782021696D706F7274616E743B0A7D0A0A2E706C2D726567696F6E2D686F7374207B0A2020706F736974696F6E3A2072656C61746976652021696D706F7274616E743B0A7D0A0A2E706C2D726567696F6E2D';
wwv_flow_imp.g_varchar2_table(151):='6F7665726C6179207B0A2020706F736974696F6E3A206162736F6C7574652021696D706F7274616E743B0A2020696E7365743A20302021696D706F7274616E743B0A20207A2D696E6465783A203432302021696D706F7274616E743B0A2020626F726465';
wwv_flow_imp.g_varchar2_table(152):='722D7261646975733A20696E68657269743B0A2020646973706C61793A20666C65782021696D706F7274616E743B0A2020616C69676E2D6974656D733A2063656E7465722021696D706F7274616E743B0A20206A7573746966792D636F6E74656E743A20';
wwv_flow_imp.g_varchar2_table(153):='63656E7465722021696D706F7274616E743B0A202070616464696E673A20313470782021696D706F7274616E743B0A20206D617267696E3A20302021696D706F7274616E743B0A20206261636B67726F756E643A20766172282D2D706C2D6261636B6472';
wwv_flow_imp.g_varchar2_table(154):='6F70292021696D706F7274616E743B0A20206261636B64726F702D66696C7465723A20626C757228347078292021696D706F7274616E743B0A20202D7765626B69742D6261636B64726F702D66696C7465723A20626C757228347078292021696D706F72';
wwv_flow_imp.g_varchar2_table(155):='74616E743B0A20206F7061636974793A20303B0A20207669736962696C6974793A2068696464656E3B0A2020706F696E7465722D6576656E74733A206E6F6E653B0A2020646972656374696F6E3A2072746C2021696D706F7274616E743B0A2020666F6E';
wwv_flow_imp.g_varchar2_table(156):='742D66616D696C793A20766172282D2D706C2D666F6E74292021696D706F7274616E743B0A20207472616E736974696F6E3A206F70616369747920302E31387320656173652C207669736962696C69747920302E31387320656173652021696D706F7274';
wwv_flow_imp.g_varchar2_table(157):='616E743B0A7D0A0A2E706C2D726567696F6E2D6F7665726C61792E69732D616374697665207B0A20206F7061636974793A20312021696D706F7274616E743B0A20207669736962696C6974793A2076697369626C652021696D706F7274616E743B0A2020';
wwv_flow_imp.g_varchar2_table(158):='706F696E7465722D6576656E74733A20616C6C2021696D706F7274616E743B0A7D0A0A406B65796672616D657320706C5370696E4357207B0A2020746F207B207472616E73666F726D3A20726F7461746528333630646567293B207D0A7D0A0A406B6579';
wwv_flow_imp.g_varchar2_table(159):='6672616D657320706C5370696E434357207B0A2020746F207B207472616E73666F726D3A20726F74617465282D333630646567293B207D0A7D0A0A406B65796672616D657320706C41726344617368207B0A20203025207B207374726F6B652D64617368';
wwv_flow_imp.g_varchar2_table(160):='61727261793A20312C203135303B207374726F6B652D646173686F66667365743A20303B207D0A2020353025207B207374726F6B652D6461736861727261793A2039322C203135303B207374726F6B652D646173686F66667365743A202D33353B207D0A';
end;
/
begin
wwv_flow_imp.g_varchar2_table(161):='202031303025207B207374726F6B652D6461736861727261793A2039322C203135303B207374726F6B652D646173686F66667365743A202D3132343B207D0A7D0A0A406B65796672616D657320706C50756C7365446F74207B0A202030252C2031303025';
wwv_flow_imp.g_varchar2_table(162):='207B207472616E73666F726D3A207363616C6528302E3838293B206F7061636974793A20302E37383B207D0A2020353025207B207472616E73666F726D3A207363616C6528312E3132293B206F7061636974793A20313B207D0A7D0A0A406B6579667261';
wwv_flow_imp.g_varchar2_table(163):='6D657320706C42726561746865207B0A202030252C2031303025207B207472616E73666F726D3A207363616C6528302E3937293B207D0A2020353025207B207472616E73666F726D3A207363616C6528312E3034293B207D0A7D0A0A406B65796672616D';
wwv_flow_imp.g_varchar2_table(164):='657320706C536F6E6172207B0A20203025207B207472616E73666F726D3A207363616C6528302E3834293B206F7061636974793A20302E37383B207D0A202031303025207B207472616E73666F726D3A207363616C6528312E3234293B206F7061636974';
wwv_flow_imp.g_varchar2_table(165):='793A20303B207D0A7D0A0A406B65796672616D657320706C446F7457617665207B0A202030252C203830252C2031303025207B207472616E73666F726D3A207472616E736C61746559283029207363616C6528302E3835293B206F7061636974793A2030';
wwv_flow_imp.g_varchar2_table(166):='2E35353B207D0A2020343025207B207472616E73666F726D3A207472616E736C61746559282D37707829207363616C6528312E31293B206F7061636974793A20313B207D0A7D0A0A406B65796672616D657320706C4261725377656570207B0A20203025';
wwv_flow_imp.g_varchar2_table(167):='207B2072696768743A202D3434253B207D0A202031303025207B2072696768743A20313034253B207D0A7D0A0A406B65796672616D657320706C42617253776565704C5452207B0A20203025207B206C6566743A202D3434253B207D0A20203130302520';
wwv_flow_imp.g_varchar2_table(168):='7B206C6566743A20313034253B207D0A7D0A0A406D656469612028707265666572732D726564756365642D6D6F74696F6E3A2072656475636529207B0A202023706172732D6C6F61646572202A2C0A202023706172732D6C6F61646572202A3A3A616674';
wwv_flow_imp.g_varchar2_table(169):='65722C0A20202E706C2D726567696F6E2D6F7665726C6179202A2C0A20202E706C2D726567696F6E2D6F7665726C6179202A3A3A6166746572207B0A20202020616E696D6174696F6E2D6475726174696F6E3A20302E30316D732021696D706F7274616E';
wwv_flow_imp.g_varchar2_table(170):='743B0A202020207472616E736974696F6E2D6475726174696F6E3A20302E30316D732021696D706F7274616E743B0A20207D0A7D0A';
end;
/
begin
wwv_flow_imp_shared.create_plugin_file(
 p_id=>wwv_flow_imp.id(934200100100003001)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_file_name=>'pars-loader.css'
,p_mime_type=>'text/css'
,p_file_charset=>'utf-8'
,p_file_content=>wwv_flow_imp.varchar2_to_blob(wwv_flow_imp.g_varchar2_table)
);
end;
/
begin
wwv_flow_imp.g_varchar2_table := wwv_flow_imp.empty_varchar2_table;
wwv_flow_imp.g_varchar2_table(1):='3B2866756E6374696F6E202877696E2C20646F6329207B0A20202775736520737472696374273B0A0A20206966202877696E2E506172734C6F616465722026262077696E2E506172734C6F616465722E76657273696F6E203D3D3D2027312E312E302729';
wwv_flow_imp.g_varchar2_table(2):='207B0A2020202072657475726E3B0A20207D0A0A20207661722044454641554C5453203D207B0A202020207469746C653A2027D8AFD8B120D8ADD8A7D98420D9BED8B1D8AFD8A7D8B2D8B42E2E2E272C0A202020207375627469746C653A2027D984D8B7';
wwv_flow_imp.g_varchar2_table(3):='D981D8A7D98B20DA86D986D8AF20D984D8ADD8B8D98720D8B4DAA9DB8CD8A8D8A720D8A8D8A7D8B4DB8CD8AF272C0A2020202065736348696E7452746C3A2027D8A8D8B1D8A7DB8C20D984D8BAD98820DAA9D984DB8CD8AF2045736320D8B1D8A720D8A8';
wwv_flow_imp.g_varchar2_table(4):='D8B2D986DB8CD8AF272C0A2020202065736348696E744C74723A202750726573732045736320746F206469736D697373270A20207D3B0A0A202076617220636667203D207B0A202020207374796C653A20276F72626974272C0A202020207468656D653A';
wwv_flow_imp.g_varchar2_table(5):='20276175746F272C0A202020207072696D617279436F6C6F723A206E756C6C2C0A20202020637573746F6D537572666163653A206E756C6C2C0A2020202067726170686963536F757263653A202769636F6E272C0A202020206772617068696355726C3A';
wwv_flow_imp.g_varchar2_table(6):='206E756C6C2C0A202020207469746C653A2044454641554C54532E7469746C652C0A202020207375627469746C653A2044454641554C54532E7375627469746C652C0A202020206D657373616765733A206E756C6C2C0A20202020696E74657276616C3A';
wwv_flow_imp.g_varchar2_table(7):='20313430302C0A20202020646972656374696F6E3A20276175746F272C0A2020202074726967676572733A20277375626D69745F6E6176272C0A202020206D6F64616C4D6F64653A202764697361626C65272C0A2020202073686F7744656C61793A2031';
wwv_flow_imp.g_varchar2_table(8):='35302C0A202020206661696C536166655365636F6E64733A2032352C0A2020202068696465417065785370696E6E65723A20747275652C0A20202020626C75724261636B64726F703A20747275652C0A202020206C696768744261636B64726F703A2066';
wwv_flow_imp.g_varchar2_table(9):='616C73652C0A2020202069676E6F726552657175657374733A205B275052494E54272C2027444F574E4C4F4144272C20274558504F5254272C2027435356272C2027504446272C2027584C53272C2027584C5358272C2027455843454C272C2027524550';
wwv_flow_imp.g_varchar2_table(10):='4F5254275D0A20207D3B0A0A2020766172206F7665726C6179456C203D206E756C6C3B0A20207661722073746174757354696D6572203D206E756C6C3B0A20207661722064656C617954696D6572203D206E756C6C3B0A2020766172206661696C536166';
wwv_flow_imp.g_varchar2_table(11):='6554696D6572203D206E756C6C3B0A20207661722065736348696E7454696D6572203D206E756C6C3B0A2020766172207375626D6974477561726454696D6572203D206E756C6C3B0A20207661722061637469766541636365707458687273203D20303B';
wwv_flow_imp.g_varchar2_table(12):='0A202076617220616374697665416A617858687273203D20303B0A202076617220686F6F6B73426F756E64203D2066616C73653B0A2020766172206572726F727357726170706564203D2066616C73653B0A2020766172206E617657726170706564203D';
wwv_flow_imp.g_varchar2_table(13):='2066616C73653B0A2020766172206C617374436C69636B65644F70744F7574203D2066616C73653B0A20207661722073686F776E42794175746F203D2066616C73653B0A20207661722064656C656761746564546F506172656E74203D2066616C73653B';
wwv_flow_imp.g_varchar2_table(14):='0A20207661722073686F776E4174203D20303B0A202076617220626F756E64526567696F6E73203D20747970656F66205765616B53657420213D3D2027756E646566696E656427203F206E6577205765616B5365742829203A206E756C6C3B0A0A202066';
wwv_flow_imp.g_varchar2_table(15):='756E6374696F6E2069734D6F64616C506167652829207B0A2020202076617220626F6479203D20646F632E626F64793B0A2020202076617220726F6F74203D20646F632E646F63756D656E74456C656D656E743B0A2020202069662028626F6479202626';
wwv_flow_imp.g_varchar2_table(16):='20280A202020202020626F64792E636C6173734C6973742E636F6E7461696E732827742D4469616C6F672D706167652729207C7C0A202020202020626F64792E636C6173734C6973742E636F6E7461696E732827742D50616765426F64792D2D6469616C';
wwv_flow_imp.g_varchar2_table(17):='6F672729207C7C0A202020202020626F64792E636C6173734C6973742E636F6E7461696E732827742D4472617765722D7061676527290A202020202929207B0A20202020202072657475726E20747275653B0A202020207D0A2020202069662028726F6F';
wwv_flow_imp.g_varchar2_table(18):='7420262620726F6F742E636C6173734C6973742E636F6E7461696E732827742D4469616C6F672D70616765272929207B0A20202020202072657475726E20747275653B0A202020207D0A20202020747279207B0A2020202020206966202877696E2E6672';
wwv_flow_imp.g_varchar2_table(19):='616D65456C656D656E742026262077696E2E6672616D65456C656D656E742E636C6F736573742026260A2020202020202020202077696E2E6672616D65456C656D656E742E636C6F7365737428272E75692D6469616C6F672C202E742D4469616C6F672C';
wwv_flow_imp.g_varchar2_table(20):='202E742D4469616C6F672D2D647261776572272929207B0A202020202020202072657475726E20747275653B0A2020202020207D0A202020207D20636174636820285F65727229207B0A20202020202072657475726E2066616C73653B0A202020207D0A';
wwv_flow_imp.g_varchar2_table(21):='2020202072657475726E2066616C73653B0A20207D0A0A202066756E6374696F6E20676574506172656E744C6F616465722829207B0A20202020747279207B0A2020202020206966202877696E2E746F702026262077696E2E746F7020213D3D2077696E';
wwv_flow_imp.g_varchar2_table(22):='2026262077696E2E746F702E506172734C6F6164657229207B0A202020202020202072657475726E2077696E2E746F702E506172734C6F616465723B0A2020202020207D0A202020207D20636174636820285F65727229207B0A20202020202072657475';
wwv_flow_imp.g_varchar2_table(23):='726E206E756C6C3B0A202020207D0A2020202072657475726E206E756C6C3B0A20207D0A0A202066756E6374696F6E20746F4C6973742876616C29207B0A202020206966202841727261792E697341727261792876616C2929207B0A2020202020207265';
wwv_flow_imp.g_varchar2_table(24):='7475726E2076616C3B0A202020207D0A2020202069662028747970656F662076616C203D3D3D2027737472696E67272026262076616C2E7472696D282929207B0A20202020202072657475726E2076616C2E73706C697428272C27292E6D61702866756E';
wwv_flow_imp.g_varchar2_table(25):='6374696F6E20287329207B0A202020202020202072657475726E20732E7472696D28293B0A2020202020207D292E66696C74657228426F6F6C65616E293B0A202020207D0A2020202072657475726E205B5D3B0A20207D0A0A202066756E6374696F6E20';
wwv_flow_imp.g_varchar2_table(26):='746F4C696E65732876616C29207B0A202020206966202841727261792E697341727261792876616C2929207B0A20202020202072657475726E2076616C2E66696C74657228426F6F6C65616E293B0A202020207D0A2020202069662028747970656F6620';
wwv_flow_imp.g_varchar2_table(27):='76616C203D3D3D2027737472696E67272026262076616C2E7472696D282929207B0A20202020202072657475726E2076616C2E73706C6974282F5C723F5C6E2F292E6D61702866756E6374696F6E20287329207B0A202020202020202072657475726E20';
wwv_flow_imp.g_varchar2_table(28):='732E7472696D28293B0A2020202020207D292E66696C74657228426F6F6C65616E293B0A202020207D0A2020202072657475726E206E756C6C3B0A20207D0A0A202066756E6374696F6E2070617273655267622873747229207B0A202020206966202821';
wwv_flow_imp.g_varchar2_table(29):='737472207C7C20747970656F662073747220213D3D2027737472696E672729207B0A20202020202072657475726E206E756C6C3B0A202020207D0A20202020766172206D203D207374722E6D61746368282F726762613F5C28285C642B292C5C732A285C';
wwv_flow_imp.g_varchar2_table(30):='642B292C5C732A285C642B29283F3A2C5C732A285B5C642E5D2B29293F5C292F69293B0A2020202069662028216D29207B0A20202020202072657475726E206E756C6C3B0A202020207D0A202020207661722061203D206D5B345D20213D3D20756E6465';
wwv_flow_imp.g_varchar2_table(31):='66696E6564203F207061727365466C6F6174286D5B345D29203A20313B0A202020206966202861203D3D3D203029207B0A20202020202072657475726E206E756C6C3B0A202020207D0A2020202072657475726E207B0A202020202020723A2070617273';
wwv_flow_imp.g_varchar2_table(32):='65496E74286D5B315D2C203130292C0A202020202020673A207061727365496E74286D5B325D2C203130292C0A202020202020623A207061727365496E74286D5B335D2C203130292C0A202020202020613A20610A202020207D3B0A20207D0A0A202066';
wwv_flow_imp.g_varchar2_table(33):='756E6374696F6E2069734461726B506167652829207B0A20202020766172206E6F646573203D205B0A202020202020646F632E717565727953656C6563746F7228272E742D4469616C6F672D626F647927292C0A202020202020646F632E717565727953';
wwv_flow_imp.g_varchar2_table(34):='656C6563746F7228272E742D426F64792D6D61696E27292C0A202020202020646F632E717565727953656C6563746F7228272E742D50616765426F647927292C0A202020202020646F632E626F64792C0A202020202020646F632E646F63756D656E7445';
wwv_flow_imp.g_varchar2_table(35):='6C656D656E740A202020205D3B0A20202020666F7220287661722069203D20303B2069203C206E6F6465732E6C656E6774683B20692B2B29207B0A20202020202069662028216E6F6465735B695D29207B0A2020202020202020636F6E74696E75653B0A';
wwv_flow_imp.g_varchar2_table(36):='2020202020207D0A20202020202076617220726762203D2070617273655267622877696E2E676574436F6D70757465645374796C65286E6F6465735B695D292E6261636B67726F756E64436F6C6F72293B0A202020202020696620282172676229207B0A';
wwv_flow_imp.g_varchar2_table(37):='2020202020202020636F6E74696E75653B0A2020202020207D0A202020202020766172206C756D203D2028302E323939202A207267622E72202B20302E353837202A207267622E67202B20302E313134202A207267622E6229202F203235353B0A202020';
wwv_flow_imp.g_varchar2_table(38):='20202072657475726E206C756D203C20302E34383B0A202020207D0A2020202072657475726E2066616C73653B0A20207D0A0A202066756E6374696F6E2069734368726F6D617469632873747229207B0A20202020696620282173747229207B0A202020';
wwv_flow_imp.g_varchar2_table(39):='20202072657475726E2066616C73653B0A202020207D0A202020207661722073203D207374722E7472696D28293B0A20202020696620282173207C7C2073203D3D3D20277472616E73706172656E7427207C7C2073203D3D3D20276E6F6E652729207B0A';
wwv_flow_imp.g_varchar2_table(40):='20202020202072657475726E2066616C73653B0A202020207D0A2020202076617220726762203D2070617273655267622873293B0A202020206966202872676229207B0A20202020202072657475726E20284D6174682E6D6178287267622E722C207267';
end;
/
begin
wwv_flow_imp.g_varchar2_table(41):='622E672C207267622E6229202D204D6174682E6D696E287267622E722C207267622E672C207267622E622929203E2031343B0A202020207D0A2020202072657475726E20747275653B0A20207D0A0A202066756E6374696F6E2067657443737356617228';
wwv_flow_imp.g_varchar2_table(42):='6E616D6529207B0A20202020747279207B0A2020202020207661722076203D2077696E2E676574436F6D70757465645374796C6528646F632E646F63756D656E74456C656D656E74292E67657450726F706572747956616C7565286E616D65293B0A2020';
wwv_flow_imp.g_varchar2_table(43):='2020202072657475726E2076203F20762E7472696D2829203A2027273B0A202020207D20636174636820285F65727229207B0A20202020202072657475726E2027273B0A202020207D0A20207D0A0A202066756E6374696F6E20726561645468656D6541';
wwv_flow_imp.g_varchar2_table(44):='6363656E7473286461726B5375726661636529207B0A20202020766172207072696D617279203D206E756C6C3B0A20202020766172207056617273203D205B0A202020202020272D2D75742D6865616465722D6261636B67726F756E642D636F6C6F7227';
wwv_flow_imp.g_varchar2_table(45):='2C0A202020202020272D2D75742D70616C657474652D7072696D617279272C0A202020202020272D2D75742D627574746F6E2D686F742D6261636B67726F756E642D636F6C6F72272C0A202020202020272D2D752D636F6C6F722D31272C0A2020202020';
wwv_flow_imp.g_varchar2_table(46):='20272D2D75742D6C696E6B2D746578742D636F6C6F72270A202020205D3B0A0A20202020666F7220287661722069203D20303B2069203C2070566172732E6C656E6774683B20692B2B29207B0A2020202020207661722076616C203D2067657443737356';
wwv_flow_imp.g_varchar2_table(47):='61722870566172735B695D293B0A2020202020206966202869734368726F6D617469632876616C2929207B0A20202020202020207072696D617279203D2076616C3B0A2020202020202020627265616B3B0A2020202020207D0A202020207D0A0A202020';
wwv_flow_imp.g_varchar2_table(48):='2069662028217072696D61727929207B0A20202020202076617220686561646572203D20646F632E717565727953656C6563746F7228272E742D4865616465722D6272616E64696E672C202E742D48656164657227293B0A202020202020696620286865';
wwv_flow_imp.g_varchar2_table(49):='6164657229207B0A2020202020202020766172206864724267203D2077696E2E676574436F6D70757465645374796C6528686561646572292E6261636B67726F756E64436F6C6F723B0A20202020202020206966202869734368726F6D61746963286864';
wwv_flow_imp.g_varchar2_table(50):='7242672929207B0A202020202020202020207072696D617279203D2068647242673B0A20202020202020207D0A2020202020207D0A202020207D0A0A2020202069662028217072696D61727929207B0A20202020202076617220686F7442746E203D2064';
wwv_flow_imp.g_varchar2_table(51):='6F632E717565727953656C6563746F7228272E742D427574746F6E2D2D686F7427293B0A20202020202069662028686F7442746E29207B0A20202020202020207661722062746E4267203D2077696E2E676574436F6D70757465645374796C6528686F74';
wwv_flow_imp.g_varchar2_table(52):='42746E292E6261636B67726F756E64436F6C6F723B0A20202020202020206966202869734368726F6D617469632862746E42672929207B0A202020202020202020207072696D617279203D2062746E42673B0A20202020202020207D0A2020202020207D';
wwv_flow_imp.g_varchar2_table(53):='0A202020207D0A0A20202020766172207265736F6C7665645072696D617279203D207072696D617279207C7C20286461726B53757266616365203F20272336306135666127203A20272332353633656227293B0A20202020766172207365636F6E646172';
wwv_flow_imp.g_varchar2_table(54):='79203D206461726B537572666163650A2020202020203F2027636F6C6F722D6D697828696E20737267622C2027202B207265736F6C7665645072696D617279202B2027203538252C202366666666666629270A2020202020203A2027636F6C6F722D6D69';
wwv_flow_imp.g_varchar2_table(55):='7828696E20737267622C2027202B207265736F6C7665645072696D617279202B2027203438252C202333386264663829273B0A0A2020202072657475726E207B0A2020202020207072696D6172793A207265736F6C7665645072696D6172792C0A202020';
wwv_flow_imp.g_varchar2_table(56):='2020207365636F6E646172793A207365636F6E646172790A202020207D3B0A20207D0A0A202066756E6374696F6E206170706C795468656D6528656C2C206F70747329207B0A20202020766172207468656D65203D20286F707473202626206F7074732E';
wwv_flow_imp.g_varchar2_table(57):='7468656D6529207C7C206366672E7468656D65207C7C20276175746F273B0A2020202076617220706167654461726B203D2069734461726B5061676528293B0A202020207661722073757266616365203D20276C69676874273B0A0A20202020656C2E73';
wwv_flow_imp.g_varchar2_table(58):='74796C652E72656D6F766550726F706572747928272D2D706C2D616363656E742D3127293B0A20202020656C2E7374796C652E72656D6F766550726F706572747928272D2D706C2D616363656E742D3227293B0A20202020656C2E7374796C652E72656D';
wwv_flow_imp.g_varchar2_table(59):='6F766550726F706572747928272D2D706C2D62672D3127293B0A20202020656C2E7374796C652E72656D6F766550726F706572747928272D2D706C2D62672D3227293B0A20202020656C2E7374796C652E72656D6F766550726F706572747928272D2D70';
wwv_flow_imp.g_varchar2_table(60):='6C2D7465787427293B0A0A20202020696620287468656D65203D3D3D20276461726B2729207B0A20202020202073757266616365203D20276461726B273B0A202020202020656C2E7374796C652E73657450726F706572747928272D2D706C2D61636365';
wwv_flow_imp.g_varchar2_table(61):='6E742D31272C20272346424335363127293B0A202020202020656C2E7374796C652E73657450726F706572747928272D2D706C2D616363656E742D32272C20272335434334414227293B0A202020207D20656C736520696620287468656D65203D3D3D20';
wwv_flow_imp.g_varchar2_table(62):='276C696768742729207B0A20202020202073757266616365203D20276C69676874273B0A202020202020656C2E7374796C652E73657450726F706572747928272D2D706C2D616363656E742D31272C20272332353633656227293B0A202020202020656C';
wwv_flow_imp.g_varchar2_table(63):='2E7374796C652E73657450726F706572747928272D2D706C2D616363656E742D32272C20272336306135666127293B0A202020207D20656C736520696620287468656D65203D3D3D2027637573746F6D2729207B0A202020202020766172207072696D61';
wwv_flow_imp.g_varchar2_table(64):='7279203D20286F707473202626206F7074732E7072696D617279436F6C6F7229207C7C206366672E7072696D617279436F6C6F72207C7C202723323536336562273B0A2020202020207661722073757266526177203D20537472696E6728286F70747320';
wwv_flow_imp.g_varchar2_table(65):='2626206F7074732E637573746F6D5375726661636529207C7C206366672E637573746F6D53757266616365207C7C20276175746F27292E7472696D28293B0A202020202020766172206C6F77657253757266203D20737572665261772E746F4C6F776572';
wwv_flow_imp.g_varchar2_table(66):='4361736528293B0A0A202020202020696620286C6F77657253757266203D3D3D20276461726B2729207B0A202020202020202073757266616365203D20276461726B273B0A2020202020207D20656C736520696620286C6F77657253757266203D3D3D20';
wwv_flow_imp.g_varchar2_table(67):='276C696768742729207B0A202020202020202073757266616365203D20276C69676874273B0A2020202020207D20656C736520696620286C6F77657253757266203D3D3D20276175746F27207C7C20217375726652617729207B0A202020202020202073';
wwv_flow_imp.g_varchar2_table(68):='757266616365203D20706167654461726B203F20276461726B27203A20276C69676874273B0A2020202020207D20656C7365207B0A202020202020202073757266616365203D20706167654461726B203F20276461726B27203A20276C69676874273B0A';
wwv_flow_imp.g_varchar2_table(69):='2020202020202020766172207061727473203D20737572665261772E73706C697428272C27292E6D61702866756E6374696F6E20287329207B2072657475726E20732E7472696D28293B207D293B0A20202020202020206966202870617274735B305D29';
wwv_flow_imp.g_varchar2_table(70):='207B20656C2E7374796C652E73657450726F706572747928272D2D706C2D616363656E742D32272C2070617274735B305D293B207D0A20202020202020206966202870617274735B315D29207B20656C2E7374796C652E73657450726F70657274792827';
wwv_flow_imp.g_varchar2_table(71):='2D2D706C2D62672D31272C2070617274735B315D293B207D0A20202020202020206966202870617274735B325D29207B20656C2E7374796C652E73657450726F706572747928272D2D706C2D62672D32272C2070617274735B325D293B207D0A20202020';
wwv_flow_imp.g_varchar2_table(72):='202020206966202870617274735B335D29207B20656C2E7374796C652E73657450726F706572747928272D2D706C2D74657874272C2070617274735B335D293B207D0A2020202020207D0A0A202020202020656C2E7374796C652E73657450726F706572';
wwv_flow_imp.g_varchar2_table(73):='747928272D2D706C2D616363656E742D31272C207072696D617279293B0A2020202020206966202821656C2E7374796C652E67657450726F706572747956616C756528272D2D706C2D616363656E742D32272929207B0A2020202020202020656C2E7374';
wwv_flow_imp.g_varchar2_table(74):='796C652E73657450726F706572747928272D2D706C2D616363656E742D32272C2027636F6C6F722D6D697828696E20737267622C2027202B207072696D617279202B2027203532252C20233338626466382927293B0A2020202020207D0A202020207D20';
wwv_flow_imp.g_varchar2_table(75):='656C7365207B0A20202020202073757266616365203D20706167654461726B203F20276461726B27203A20276C69676874273B0A202020202020766172206272616E64203D20726561645468656D65416363656E747328706167654461726B293B0A2020';
wwv_flow_imp.g_varchar2_table(76):='20202020656C2E7374796C652E73657450726F706572747928272D2D706C2D616363656E742D31272C206272616E642E7072696D617279293B0A202020202020656C2E7374796C652E73657450726F706572747928272D2D706C2D616363656E742D3227';
wwv_flow_imp.g_varchar2_table(77):='2C206272616E642E7365636F6E64617279293B0A202020207D0A0A20202020656C2E7365744174747269627574652827646174612D73757266616365272C2073757266616365293B0A20202020656C2E636C6173734C6973742E746F67676C652827706C';
wwv_flow_imp.g_varchar2_table(78):='2D6E6F2D626C7572272C20216366672E626C75724261636B64726F70293B0A20202020656C2E636C6173734C6973742E746F67676C652827706C2D6C696768742D6261636B64726F70272C2021216366672E6C696768744261636B64726F70293B0A2020';
wwv_flow_imp.g_varchar2_table(79):='7D0A0A202066756E6374696F6E20697356616C696455726C2873726329207B0A202020206966202821737263207C7C20747970656F662073726320213D3D2027737472696E672729207B0A20202020202072657475726E2066616C73653B0A202020207D';
wwv_flow_imp.g_varchar2_table(80):='0A202020207661722073203D207372632E7472696D28293B0A20202020696620282173207C7C20732E636861724174283029203D3D3D20273C2729207B0A20202020202072657475726E2066616C73653B0A202020207D0A2020202072657475726E2073';
end;
/
begin
wwv_flow_imp.g_varchar2_table(81):='2E696E6465784F6628272F272920213D3D202D31207C7C20732E696E6465784F6628272E272920213D3D202D31207C7C20732E696E6465784F662827646174613A696D6167652F2729203D3D3D20303B0A20207D0A0A202066756E6374696F6E2066696E';
wwv_flow_imp.g_varchar2_table(82):='64446F6D41707049636F6E28746172676574446F6329207B0A202020206966202821746172676574446F6329207B0A20202020202072657475726E206E756C6C3B0A202020207D0A202020207661722073656C6563746F7273203D205B0A202020202020';
wwv_flow_imp.g_varchar2_table(83):='276C696E6B5B72656C3D226170706C652D746F7563682D69636F6E225D5B687265665D272C0A202020202020276C696E6B5B72656C3D2269636F6E225D5B73697A65733D2231393278313932225D5B687265665D272C0A202020202020276C696E6B5B72';
wwv_flow_imp.g_varchar2_table(84):='656C3D2269636F6E225D5B73697A65733D2235313278353132225D5B687265665D272C0A202020202020276C696E6B5B72656C3D2269636F6E225D5B687265662A3D226170702D69636F6E225D272C0A202020202020276C696E6B5B72656C3D2273686F';
wwv_flow_imp.g_varchar2_table(85):='72746375742069636F6E225D5B687265662A3D226170702D69636F6E225D270A202020205D3B0A20202020666F7220287661722069203D20303B2069203C2073656C6563746F72732E6C656E6774683B20692B2B29207B0A202020202020766172206C69';
wwv_flow_imp.g_varchar2_table(86):='6E6B203D20746172676574446F632E717565727953656C6563746F722873656C6563746F72735B695D293B0A202020202020696620286C696E6B29207B0A20202020202020207661722068726566203D206C696E6B2E6765744174747269627574652827';
wwv_flow_imp.g_varchar2_table(87):='6872656627293B0A202020202020202069662028697356616C696455726C28687265662929207B0A2020202020202020202072657475726E20687265663B0A20202020202020207D0A2020202020207D0A202020207D0A2020202072657475726E206E75';
wwv_flow_imp.g_varchar2_table(88):='6C6C3B0A20207D0A0A202066756E6374696F6E2066696E64446F6D4170704C6F676F28746172676574446F6329207B0A202020206966202821746172676574446F6329207B0A20202020202072657475726E206E756C6C3B0A202020207D0A2020202076';
wwv_flow_imp.g_varchar2_table(89):='61722073656C6563746F7273203D205B272E742D4865616465722D6C6F676F2D6C696E6B20696D67272C20272E742D4865616465722D6C6F676F20696D67275D3B0A20202020666F7220287661722069203D20303B2069203C2073656C6563746F72732E';
wwv_flow_imp.g_varchar2_table(90):='6C656E6774683B20692B2B29207B0A20202020202076617220696D67203D20746172676574446F632E717565727953656C6563746F722873656C6563746F72735B695D293B0A20202020202069662028696D6729207B0A20202020202020207661722073';
wwv_flow_imp.g_varchar2_table(91):='7263203D20696D672E676574417474726962757465282773726327293B0A202020202020202069662028697356616C696455726C287372632929207B0A2020202020202020202072657475726E207372633B0A20202020202020207D0A2020202020207D';
wwv_flow_imp.g_varchar2_table(92):='0A202020207D0A2020202072657475726E206E756C6C3B0A20207D0A0A202066756E6374696F6E2073656172636857697468506172656E742866696E64657229207B0A20202020766172206C6F63616C203D2066696E64657228646F63293B0A20202020';
wwv_flow_imp.g_varchar2_table(93):='696620286C6F63616C29207B0A20202020202072657475726E206C6F63616C3B0A202020207D0A20202020747279207B0A2020202020206966202877696E2E706172656E742026262077696E2E706172656E7420213D3D2077696E2026262077696E2E70';
wwv_flow_imp.g_varchar2_table(94):='6172656E742E646F63756D656E7429207B0A202020202020202072657475726E2066696E6465722877696E2E706172656E742E646F63756D656E74293B0A2020202020207D0A202020207D20636174636820285F65727229207B0A202020202020726574';
wwv_flow_imp.g_varchar2_table(95):='75726E206E756C6C3B0A202020207D0A2020202072657475726E206E756C6C3B0A20207D0A0A202066756E6374696F6E207265736F6C76654772617068696355726C286F7665727269646529207B0A20202020696620286F7665727269646520213D3D20';
wwv_flow_imp.g_varchar2_table(96):='756E646566696E6564202626206F7665727269646520213D3D206E756C6C20262620537472696E67286F76657272696465292E7472696D282920213D3D20272729207B0A2020202020207661722076616C203D20537472696E67286F7665727269646529';
wwv_flow_imp.g_varchar2_table(97):='2E7472696D28293B0A2020202020206966202876616C203D3D3D20275F5F4E4F4E455F5F27207C7C2076616C2E746F4C6F776572436173652829203D3D3D20276E6F6E652729207B0A202020202020202072657475726E206E756C6C3B0A202020202020';
wwv_flow_imp.g_varchar2_table(98):='7D0A2020202020206966202876616C203D3D3D20275F5F49434F4E5F5F27207C7C2076616C2E746F4C6F776572436173652829203D3D3D202769636F6E2729207B0A202020202020202072657475726E2073656172636857697468506172656E74286669';
wwv_flow_imp.g_varchar2_table(99):='6E64446F6D41707049636F6E293B0A2020202020207D0A2020202020206966202876616C203D3D3D20275F5F4C4F474F5F5F27207C7C2076616C2E746F4C6F776572436173652829203D3D3D20276C6F676F2729207B0A20202020202020207265747572';
wwv_flow_imp.g_varchar2_table(100):='6E2073656172636857697468506172656E742866696E64446F6D4170704C6F676F293B0A2020202020207D0A20202020202072657475726E20697356616C696455726C2876616C29203F2076616C203A206E756C6C3B0A202020207D0A0A202020207661';
wwv_flow_imp.g_varchar2_table(101):='72206D6F6465203D20537472696E67286366672E67726170686963536F75726365207C7C202769636F6E27292E746F4C6F7765724361736528293B0A20202020696620286D6F6465203D3D3D20276E6F6E652729207B0A20202020202072657475726E20';
wwv_flow_imp.g_varchar2_table(102):='6E756C6C3B0A202020207D0A2020202069662028697356616C696455726C286366672E6772617068696355726C2929207B0A20202020202072657475726E206366672E6772617068696355726C2E7472696D28293B0A202020207D0A2020202069662028';
wwv_flow_imp.g_varchar2_table(103):='6D6F6465203D3D3D2027637573746F6D2729207B0A20202020202072657475726E206E756C6C3B0A202020207D0A20202020696620286D6F6465203D3D3D202769636F6E2729207B0A20202020202072657475726E207365617263685769746850617265';
wwv_flow_imp.g_varchar2_table(104):='6E742866696E64446F6D41707049636F6E293B0A202020207D0A20202020696620286D6F6465203D3D3D20276C6F676F2729207B0A20202020202072657475726E2073656172636857697468506172656E742866696E64446F6D4170704C6F676F293B0A';
wwv_flow_imp.g_varchar2_table(105):='202020207D0A2020202072657475726E206E756C6C3B0A20207D0A0A202066756E6374696F6E206275696C64436F7265286772617068696355726C29207B0A2020202076617220636F7265203D20646F632E637265617465456C656D656E742827646976';
wwv_flow_imp.g_varchar2_table(106):='27293B0A20202020636F72652E636C6173734E616D65203D2027706C2D636F7265273B0A20202020696620286772617068696355726C29207B0A20202020202076617220696D67203D20646F632E637265617465456C656D656E742827696D6727293B0A';
wwv_flow_imp.g_varchar2_table(107):='202020202020696D672E616C74203D2027273B0A202020202020696D672E737263203D206772617068696355726C3B0A202020202020696D672E6F6E6572726F72203D2066756E6374696F6E202829207B0A2020202020202020636F72652E696E6E6572';
wwv_flow_imp.g_varchar2_table(108):='48544D4C203D20273C7370616E20636C6173733D22706C2D636F72652D646F74223E3C2F7370616E3E273B0A2020202020207D3B0A202020202020636F72652E617070656E644368696C6428696D67293B0A202020207D20656C7365207B0A2020202020';
wwv_flow_imp.g_varchar2_table(109):='20636F72652E696E6E657248544D4C203D20273C7370616E20636C6173733D22706C2D636F72652D646F74223E3C2F7370616E3E273B0A202020207D0A2020202072657475726E20636F72653B0A20207D0A0A202066756E6374696F6E2072656E646572';
wwv_flow_imp.g_varchar2_table(110):='56697375616C28636F6E7461696E65722C207374796C654E616D652C206772617068696355726C29207B0A20202020636F6E7461696E65722E696E6E657248544D4C203D2027273B0A0A20202020696620287374796C654E616D65203D3D3D202770756C';
wwv_flow_imp.g_varchar2_table(111):='73652729207B0A2020202020207661722077726170203D20646F632E637265617465456C656D656E74282764697627293B0A202020202020777261702E636C6173734E616D65203D2027706C2D70756C73652D77726170273B0A20202020202077726170';
wwv_flow_imp.g_varchar2_table(112):='2E696E6E657248544D4C203D20273C7370616E20636C6173733D22706C2D70756C73652D68616C6F223E3C2F7370616E3E3C7370616E20636C6173733D22706C2D70756C73652D68616C6F20706C2D70756C73652D68616C6F2D2D32223E3C2F7370616E';
wwv_flow_imp.g_varchar2_table(113):='3E273B0A202020202020777261702E617070656E644368696C64286275696C64436F7265286772617068696355726C29293B0A202020202020636F6E7461696E65722E617070656E644368696C642877726170293B0A20202020202072657475726E3B0A';
wwv_flow_imp.g_varchar2_table(114):='202020207D0A0A20202020696620287374796C654E616D65203D3D3D20277370696E6E65722729207B0A202020202020636F6E7461696E65722E696E6E657248544D4C203D0A2020202020202020273C73766720636C6173733D22706C2D7370696E6E65';
wwv_flow_imp.g_varchar2_table(115):='722D737667222076696577426F783D223020302035302035302220617269612D68696464656E3D2274727565223E27202B0A20202020202020202020273C636972636C6520636C6173733D22706C2D7370696E6E65722D747261636B222063783D223235';
wwv_flow_imp.g_varchar2_table(116):='222063793D2232352220723D223230223E3C2F636972636C653E27202B0A20202020202020202020273C636972636C6520636C6173733D22706C2D7370696E6E65722D617263222063783D223235222063793D2232352220723D223230223E3C2F636972';
wwv_flow_imp.g_varchar2_table(117):='636C653E27202B0A2020202020202020273C2F7376673E273B0A20202020202072657475726E3B0A202020207D0A0A20202020696620287374796C654E616D65203D3D3D2027646F74732729207B0A202020202020766172206457726170203D20646F63';
wwv_flow_imp.g_varchar2_table(118):='2E637265617465456C656D656E74282764697627293B0A20202020202064577261702E636C6173734E616D65203D2027706C2D646F74732D77726170273B0A202020202020696620286772617068696355726C29207B0A20202020202020206457726170';
wwv_flow_imp.g_varchar2_table(119):='2E617070656E644368696C64286275696C64436F7265286772617068696355726C29293B0A2020202020207D0A20202020202076617220646F7473203D20646F632E637265617465456C656D656E74282764697627293B0A202020202020646F74732E63';
wwv_flow_imp.g_varchar2_table(120):='6C6173734E616D65203D2027706C2D646F7473273B0A202020202020646F74732E696E6E657248544D4C203D20273C7370616E3E3C2F7370616E3E3C7370616E3E3C2F7370616E3E3C7370616E3E3C2F7370616E3E273B0A20202020202064577261702E';
end;
/
begin
wwv_flow_imp.g_varchar2_table(121):='617070656E644368696C6428646F7473293B0A202020202020636F6E7461696E65722E617070656E644368696C64286457726170293B0A20202020202072657475726E3B0A202020207D0A0A20202020766172206F72626974203D20646F632E63726561';
wwv_flow_imp.g_varchar2_table(122):='7465456C656D656E74282764697627293B0A202020206F726269742E636C6173734E616D65203D2027706C2D6F72626974273B0A202020206F726269742E696E6E657248544D4C203D20273C7370616E20636C6173733D22706C2D72696E67223E3C2F73';
wwv_flow_imp.g_varchar2_table(123):='70616E3E3C7370616E20636C6173733D22706C2D72696E6720706C2D72696E672D2D696E6E6572223E3C2F7370616E3E273B0A202020206F726269742E617070656E644368696C64286275696C64436F7265286772617068696355726C29293B0A202020';
wwv_flow_imp.g_varchar2_table(124):='20636F6E7461696E65722E617070656E644368696C64286F72626974293B0A20207D0A0A202066756E6374696F6E2069734C74724D6F6465286469724F707429207B0A2020202076617220646972203D206469724F7074207C7C206366672E6469726563';
wwv_flow_imp.g_varchar2_table(125):='74696F6E207C7C20276175746F273B0A2020202069662028646972203D3D3D20276C74722729207B0A20202020202072657475726E20747275653B0A202020207D0A2020202069662028646972203D3D3D202772746C2729207B0A202020202020726574';
wwv_flow_imp.g_varchar2_table(126):='75726E2066616C73653B0A202020207D0A2020202072657475726E2028646F632E646F63756D656E74456C656D656E742E67657441747472696275746528276469722729207C7C202727292E746F4C6F77657243617365282920213D3D202772746C273B';
wwv_flow_imp.g_varchar2_table(127):='0A20207D0A0A202066756E6374696F6E206765744F724372656174654F7665726C61792829207B0A20202020696620286F7665726C6179456C20262620646F632E626F64792E636F6E7461696E73286F7665726C6179456C2929207B0A20202020202072';
wwv_flow_imp.g_varchar2_table(128):='657475726E206F7665726C6179456C3B0A202020207D0A202020206F7665726C6179456C203D20646F632E676574456C656D656E74427949642827706172732D6C6F6164657227293B0A20202020696620286F7665726C6179456C29207B0A2020202020';
wwv_flow_imp.g_varchar2_table(129):='2072657475726E206F7665726C6179456C3B0A202020207D0A202020206F7665726C6179456C203D20646F632E637265617465456C656D656E74282764697627293B0A202020206F7665726C6179456C2E6964203D2027706172732D6C6F61646572273B';
wwv_flow_imp.g_varchar2_table(130):='0A202020206F7665726C6179456C2E636C6173734E616D65203D2027706C2D726F6F74273B0A202020206F7665726C6179456C2E7365744174747269627574652827726F6C65272C202773746174757327293B0A202020206F7665726C6179456C2E7365';
wwv_flow_imp.g_varchar2_table(131):='744174747269627574652827617269612D6C697665272C2027706F6C69746527293B0A202020206F7665726C6179456C2E7365744174747269627574652827617269612D62757379272C20277472756527293B0A202020206F7665726C6179456C2E696E';
wwv_flow_imp.g_varchar2_table(132):='6E657248544D4C203D0A202020202020273C64697620636C6173733D22706C2D746F706261722D747261636B223E3C2F6469763E27202B0A202020202020273C64697620636C6173733D22706C2D746F706261722D70696C6C223E3C7370616E20636C61';
wwv_flow_imp.g_varchar2_table(133):='73733D22706C2D746F706261722D646F74223E3C2F7370616E3E3C7370616E20636C6173733D22706C2D746F706261722D74657874223E3C2F7370616E3E3C2F6469763E27202B0A202020202020273C64697620636C6173733D22706C2D63617264223E';
wwv_flow_imp.g_varchar2_table(134):='27202B0A2020202020202020273C64697620636C6173733D22706C2D76697375616C223E3C2F6469763E27202B0A2020202020202020273C64697620636C6173733D22706C2D737461747573223E3C2F6469763E27202B0A2020202020202020273C6469';
wwv_flow_imp.g_varchar2_table(135):='7620636C6173733D22706C2D737562223E3C2F6469763E27202B0A2020202020202020273C64697620636C6173733D22706C2D626172223E3C2F6469763E27202B0A2020202020202020273C64697620636C6173733D22706C2D6573632D68696E74223E';
wwv_flow_imp.g_varchar2_table(136):='3C2F6469763E27202B0A202020202020273C2F6469763E273B0A20202020646F632E626F64792E617070656E644368696C64286F7665726C6179456C293B0A2020202072657475726E206F7665726C6179456C3B0A20207D0A0A202066756E6374696F6E';
wwv_flow_imp.g_varchar2_table(137):='206D61746368657349676E6F726564287465787429207B0A20202020766172206C697374203D20746F4C697374286366672E69676E6F72655265717565737473293B0A20202020696620282174657874207C7C20216C6973742E6C656E67746829207B0A';
wwv_flow_imp.g_varchar2_table(138):='20202020202072657475726E2066616C73653B0A202020207D0A20202020766172207570706572203D20537472696E672874657874292E746F55707065724361736528293B0A20202020666F7220287661722069203D20303B2069203C206C6973742E6C';
wwv_flow_imp.g_varchar2_table(139):='656E6774683B20692B2B29207B0A2020202020206966202875707065722E696E6465784F66286C6973745B695D2E746F55707065724361736528292920213D3D202D3129207B0A202020202020202072657475726E20747275653B0A2020202020207D0A';
wwv_flow_imp.g_varchar2_table(140):='202020207D0A2020202072657475726E2066616C73653B0A20207D0A0A202066756E6374696F6E2069734F707465644F7574286E6F646529207B0A2020202072657475726E202121286E6F6465202626206E6F64652E636C6F73657374202626206E6F64';
wwv_flow_imp.g_varchar2_table(141):='652E636C6F7365737428275B646174612D6E6F2D6C6F616465725D2C202E6A732D6E6F2D6C6F616465722729293B0A20207D0A0A202066756E6374696F6E2073686F756C64536B6970526571756573742872657129207B0A20202020696620286C617374';
wwv_flow_imp.g_varchar2_table(142):='436C69636B65644F70744F757429207B0A2020202020206C617374436C69636B65644F70744F7574203D2066616C73653B0A20202020202072657475726E20747275653B0A202020207D0A202020206966202869734F707465644F757428646F632E6163';
wwv_flow_imp.g_varchar2_table(143):='74697665456C656D656E742929207B0A20202020202072657475726E20747275653B0A202020207D0A2020202072657475726E206D61746368657349676E6F72656428726571293B0A20207D0A0A202066756E6374696F6E2073686F756C64536B697055';
wwv_flow_imp.g_varchar2_table(144):='726C2875726C29207B0A20202020696620282175726C207C7C20747970656F662075726C20213D3D2027737472696E672729207B0A20202020202072657475726E20747275653B0A202020207D0A20202020766172207472696D6D6564203D2075726C2E';
wwv_flow_imp.g_varchar2_table(145):='7472696D28293B0A2020202069662028217472696D6D6564207C7C207472696D6D65642E636861724174283029203D3D3D2027232729207B0A20202020202072657475726E20747275653B0A202020207D0A20202020766172206C6F776572203D207472';
wwv_flow_imp.g_varchar2_table(146):='696D6D65642E746F4C6F7765724361736528293B0A20202020696620286C6F7765722E696E6465784F6628276A6176617363726970743A2729203D3D3D2030207C7C0A20202020202020206C6F7765722E696E6465784F6628276D61696C746F3A272920';
wwv_flow_imp.g_varchar2_table(147):='3D3D3D2030207C7C0A20202020202020206C6F7765722E696E6465784F66282774656C3A2729203D3D3D2030207C7C0A20202020202020206C6F7765722E696E6465784F662827626C6F623A2729203D3D3D2030207C7C0A20202020202020206C6F7765';
wwv_flow_imp.g_varchar2_table(148):='722E696E6465784F662827646174613A2729203D3D3D2030207C7C0A20202020202020206C6F7765722E696E6465784F6628276170706C69636174696F6E5F70726F636573733D272920213D3D202D3129207B0A20202020202072657475726E20747275';
wwv_flow_imp.g_varchar2_table(149):='653B0A202020207D0A2020202072657475726E206D61746368657349676E6F726564287472696D6D6564293B0A20207D0A0A202066756E6374696F6E2068617356616C69646174696F6E4572726F72732829207B0A2020202069662028646F632E717565';
wwv_flow_imp.g_varchar2_table(150):='727953656C6563746F7228272E617065782D706167652D6974656D2D6572726F72272929207B0A20202020202072657475726E20747275653B0A202020207D0A2020202076617220626F78203D20646F632E676574456C656D656E744279496428274150';
wwv_flow_imp.g_varchar2_table(151):='45585F4552524F525F4D45535341474527293B0A2020202072657475726E20212128626F782026262021626F782E636C6173734C6973742E636F6E7461696E732827752D56697375616C6C7948696464656E272920262620626F782E74657874436F6E74';
wwv_flow_imp.g_varchar2_table(152):='656E742E7472696D2829293B0A20207D0A0A202066756E6374696F6E20697354726967676572456E61626C6564286B696E6429207B0A202020207661722073636F7065203D20537472696E67286366672E7472696767657273207C7C20277375626D6974';
wwv_flow_imp.g_varchar2_table(153):='5F6E617627292E746F4C6F7765724361736528293B0A202020206966202873636F7065203D3D3D20276D616E75616C2729207B0A20202020202072657475726E2066616C73653B0A202020207D0A20202020696620286B696E64203D3D3D20277375626D';
wwv_flow_imp.g_varchar2_table(154):='69742729207B0A20202020202072657475726E2073636F7065203D3D3D20277375626D69745F6F6E6C7927207C7C2073636F7065203D3D3D20277375626D69745F6E617627207C7C2073636F7065203D3D3D20277375626D69745F616A617827207C7C20';
wwv_flow_imp.g_varchar2_table(155):='73636F7065203D3D3D2027616C6C273B0A202020207D0A20202020696620286B696E64203D3D3D20276E61762729207B0A20202020202072657475726E2073636F7065203D3D3D20277375626D69745F6E617627207C7C2073636F7065203D3D3D202761';
wwv_flow_imp.g_varchar2_table(156):='6C6C273B0A202020207D0A20202020696620286B696E64203D3D3D2027616A61782729207B0A20202020202072657475726E2073636F7065203D3D3D20277375626D69745F616A617827207C7C2073636F7065203D3D3D2027616C6C273B0A202020207D';
wwv_flow_imp.g_varchar2_table(157):='0A2020202072657475726E2066616C73653B0A20207D0A0A202066756E6374696F6E20636F6E666967757265286F7074696F6E7329207B0A2020202069662028216F7074696F6E73207C7C20747970656F66206F7074696F6E7320213D3D20276F626A65';
wwv_flow_imp.g_varchar2_table(158):='63742729207B0A20202020202072657475726E3B0A202020207D0A20202020666F722028766172206B20696E206F7074696F6E7329207B0A202020202020696620284F626A6563742E70726F746F747970652E6861734F776E50726F70657274792E6361';
wwv_flow_imp.g_varchar2_table(159):='6C6C286F7074696F6E732C206B292026260A202020202020202020206F7074696F6E735B6B5D20213D3D20756E646566696E65642026260A202020202020202020206F7074696F6E735B6B5D20213D3D206E756C6C29207B0A2020202020202020696620';
wwv_flow_imp.g_varchar2_table(160):='28286B203D3D3D20277469746C6527207C7C206B203D3D3D20277375627469746C652729202626206F7074696F6E735B6B5D203D3D3D20272729207B0A20202020202020202020636F6E74696E75653B0A20202020202020207D0A202020202020202069';
end;
/
begin
wwv_flow_imp.g_varchar2_table(161):='662028286B203D3D3D2027747269676765727327207C7C206B203D3D3D20277374796C6527207C7C206B203D3D3D20276D6F64616C4D6F646527207C7C206B203D3D3D20277468656D6527292026260A2020202020202020202020206F7074696F6E735B';
wwv_flow_imp.g_varchar2_table(162):='6B5D203D3D3D2027696E68657269742729207B0A20202020202020202020636F6E74696E75653B0A20202020202020207D0A20202020202020206366675B6B5D203D206F7074696F6E735B6B5D3B0A2020202020207D0A202020207D0A20207D0A0A2020';
wwv_flow_imp.g_varchar2_table(163):='66756E6374696F6E20636C65617254696D6572732829207B0A20202020636C656172496E74657276616C2873746174757354696D6572293B0A20202020636C65617254696D656F75742864656C617954696D6572293B0A20202020636C65617254696D65';
wwv_flow_imp.g_varchar2_table(164):='6F7574286661696C5361666554696D6572293B0A20202020636C65617254696D656F75742865736348696E7454696D6572293B0A20202020636C65617254696D656F7574287375626D6974477561726454696D6572293B0A20207D0A0A202066756E6374';
wwv_flow_imp.g_varchar2_table(165):='696F6E2072656E6465724E6F77286F7074732C2069734175746F29207B0A202020206966202821646F632E626F647929207B0A20202020202072657475726E3B0A202020207D0A2020202073686F776E42794175746F203D20212169734175746F3B0A20';
wwv_flow_imp.g_varchar2_table(166):='20202064656C656761746564546F506172656E74203D2066616C73653B0A2020202073686F776E4174203D20446174652E6E6F7728293B0A0A2020202076617220656C203D206765744F724372656174654F7665726C617928293B0A2020202076617220';
wwv_flow_imp.g_varchar2_table(167):='7374796C654E616D65203D20286F707473202626206F7074732E7374796C65202626206F7074732E7374796C6520213D3D2027696E68657269742729203F206F7074732E7374796C65203A20286366672E7374796C65207C7C20276F7262697427293B0A';
wwv_flow_imp.g_varchar2_table(168):='20202020766172206C7472203D2069734C74724D6F6465286F707473202626206F7074732E646972656374696F6E293B0A20202020766172206772617068696355726C203D207265736F6C76654772617068696355726C286F70747320262620286F7074';
wwv_flow_imp.g_varchar2_table(169):='732E6772617068696355726C20213D3D20756E646566696E6564203F206F7074732E6772617068696355726C203A206F7074732E6C6F676F55726C29293B0A0A20202020656C2E7365744174747269627574652827646174612D7374796C65272C207374';
wwv_flow_imp.g_varchar2_table(170):='796C654E616D65293B0A20202020656C2E636C6173734C6973742E746F67676C65282769732D6C7472272C206C7472293B0A20202020656C2E636C6173734C6973742E746F67676C65282769732D636F6D70616374272C2069734D6F64616C5061676528';
wwv_flow_imp.g_varchar2_table(171):='29293B0A20202020656C2E636C6173734C6973742E72656D6F7665282773686F772D6573632D68696E7427293B0A202020206170706C795468656D6528656C2C206F707473293B0A0A20202020696620287374796C654E616D6520213D3D2027746F7062';
wwv_flow_imp.g_varchar2_table(172):='61722729207B0A20202020202072656E64657256697375616C28656C2E717565727953656C6563746F7228272E706C2D76697375616C27292C207374796C654E616D652C206772617068696355726C293B0A202020207D0A0A20202020766172206D7367';
wwv_flow_imp.g_varchar2_table(173):='73203D20746F4C696E6573286F707473202626206F7074732E6D6573736167657329207C7C20746F4C696E6573286366672E6D65737361676573293B0A20202020766172207469746C6554657874203D206D736773203F206D7367735B305D203A202828';
wwv_flow_imp.g_varchar2_table(174):='6F707473202626206F7074732E7469746C6529207C7C206366672E7469746C65207C7C2044454641554C54532E7469746C65293B0A202020207661722073756254657874203D20286F70747320262620747970656F66206F7074732E7375627469746C65';
wwv_flow_imp.g_varchar2_table(175):='203D3D3D2027737472696E672729203F206F7074732E7375627469746C65203A20286366672E7375627469746C65207C7C202727293B0A0A2020202076617220737461747573456C203D20656C2E717565727953656C6563746F7228272E706C2D737461';
wwv_flow_imp.g_varchar2_table(176):='74757327293B0A2020202076617220737562456C203D20656C2E717565727953656C6563746F7228272E706C2D73756227293B0A2020202076617220746F7054657874456C203D20656C2E717565727953656C6563746F7228272E706C2D746F70626172';
wwv_flow_imp.g_varchar2_table(177):='2D7465787427293B0A2020202076617220657363456C203D20656C2E717565727953656C6563746F7228272E706C2D6573632D68696E7427293B0A0A20202020737461747573456C2E74657874436F6E74656E74203D207469746C65546578743B0A2020';
wwv_flow_imp.g_varchar2_table(178):='2020737562456C2E74657874436F6E74656E74203D20737562546578743B0A20202020737562456C2E7374796C652E646973706C6179203D2073756254657874203F202727203A20276E6F6E65273B0A0A2020202069662028746F7054657874456C2920';
wwv_flow_imp.g_varchar2_table(179):='7B0A202020202020746F7054657874456C2E74657874436F6E74656E74203D207469746C65546578743B0A202020202020656C2E636C6173734C6973742E746F67676C6528276861732D746F706261722D6C6162656C272C202121286F70747320262620';
wwv_flow_imp.g_varchar2_table(180):='6F7074732E7469746C6529293B0A202020207D0A0A2020202069662028657363456C29207B0A202020202020657363456C2E74657874436F6E74656E74203D206C7472203F2044454641554C54532E65736348696E744C7472203A2044454641554C5453';
wwv_flow_imp.g_varchar2_table(181):='2E65736348696E7452746C3B0A202020207D0A0A20202020696620286366672E68696465417065785370696E6E6572202626207374796C654E616D6520213D3D2027746F706261722729207B0A202020202020646F632E626F64792E636C6173734C6973';
wwv_flow_imp.g_varchar2_table(182):='742E6164642827706C2D686964652D617065782D7370696E6E657227293B0A202020207D0A0A20202020766F696420656C2E6F66667365744865696768743B0A20202020656C2E636C6173734C6973742E616464282769732D61637469766527293B0A0A';
wwv_flow_imp.g_varchar2_table(183):='20202020636C656172496E74657276616C2873746174757354696D6572293B0A20202020696620286D736773202626206D7367732E6C656E677468203E203129207B0A20202020202076617220696478203D20303B0A2020202020207661722073746570';
wwv_flow_imp.g_varchar2_table(184):='203D207061727365496E7428286F707473202626206F7074732E696E74657276616C29207C7C206366672E696E74657276616C2C20313029207C7C20313430303B0A20202020202073746174757354696D6572203D20736574496E74657276616C286675';
wwv_flow_imp.g_varchar2_table(185):='6E6374696F6E202829207B0A2020202020202020696478203D204D6174682E6D696E28696478202B20312C206D7367732E6C656E677468202D2031293B0A2020202020202020737461747573456C2E74657874436F6E74656E74203D206D7367735B6964';
wwv_flow_imp.g_varchar2_table(186):='785D3B0A202020202020202069662028746F7054657874456C29207B0A20202020202020202020746F7054657874456C2E74657874436F6E74656E74203D206D7367735B6964785D3B0A20202020202020207D0A20202020202020206966202869647820';
wwv_flow_imp.g_varchar2_table(187):='3D3D3D206D7367732E6C656E677468202D203129207B0A20202020202020202020636C656172496E74657276616C2873746174757354696D6572293B0A20202020202020207D0A2020202020207D2C2073746570293B0A202020207D0A0A20202020636C';
wwv_flow_imp.g_varchar2_table(188):='65617254696D656F7574286661696C5361666554696D6572293B0A20202020636C65617254696D656F75742865736348696E7454696D6572293B0A202020207661722074696D656F7574536563203D207061727365496E74286366672E6661696C536166';
wwv_flow_imp.g_varchar2_table(189):='655365636F6E64732C203130293B0A202020206966202874696D656F7574536563203E203029207B0A20202020202065736348696E7454696D6572203D2073657454696D656F75742866756E6374696F6E202829207B0A20202020202020206966202869';
wwv_flow_imp.g_varchar2_table(190):='7356697369626C65282929207B0A20202020202020202020656C2E636C6173734C6973742E616464282773686F772D6573632D68696E7427293B0A20202020202020207D0A2020202020207D2C204D6174682E6D696E28363030302C204D6174682E6D61';
wwv_flow_imp.g_varchar2_table(191):='7828323530302C2074696D656F7574536563202A203330302929293B0A0A2020202020206661696C5361666554696D6572203D2073657454696D656F75742866756E6374696F6E202829207B0A202020202020202069662028697356697369626C652829';
wwv_flow_imp.g_varchar2_table(192):='29207B0A202020202020202020206869646528293B0A20202020202020207D0A2020202020207D2C2074696D656F7574536563202A2031303030293B0A202020207D0A20207D0A0A202066756E6374696F6E2073686F77496E7465726E616C286172672C';
wwv_flow_imp.g_varchar2_table(193):='207375624172672C2069734175746F2C2064656C61794D7329207B0A20202020766172206F707473203D20747970656F6620617267203D3D3D2027737472696E6727203F207B207469746C653A206172672C207375627469746C653A2073756241726720';
wwv_flow_imp.g_varchar2_table(194):='7D203A2028617267207C7C207B7D293B0A20202020636C65617254696D656F75742864656C617954696D6572293B0A202020207661722077616974203D2064656C61794D7320213D3D20756E646566696E65642026262064656C61794D7320213D3D206E';
wwv_flow_imp.g_varchar2_table(195):='756C6C203F207061727365496E742864656C61794D732C20313029203A20303B0A202020206966202877616974203E203029207B0A20202020202073686F776E42794175746F203D20212169734175746F3B0A20202020202064656C617954696D657220';
wwv_flow_imp.g_varchar2_table(196):='3D2073657454696D656F75742866756E6374696F6E202829207B0A202020202020202072656E6465724E6F77286F7074732C2069734175746F293B0A2020202020207D2C2077616974293B0A202020207D20656C7365207B0A20202020202072656E6465';
wwv_flow_imp.g_varchar2_table(197):='724E6F77286F7074732C2069734175746F293B0A202020207D0A20207D0A0A202066756E6374696F6E20747269676765724175746F2829207B0A202020207661722077616974203D207061727365496E74286366672E73686F7744656C61792C20313029';
wwv_flow_imp.g_varchar2_table(198):='3B0A202020206966202869734E614E287761697429207C7C2077616974203C203029207B0A20202020202077616974203D20303B0A202020207D0A0A202020206966202869734D6F64616C50616765282929207B0A202020202020766172206D6F646520';
wwv_flow_imp.g_varchar2_table(199):='3D20537472696E67286366672E6D6F64616C4D6F6465207C7C202764697361626C6527292E746F4C6F7765724361736528293B0A202020202020696620286D6F6465203D3D3D202764697361626C652729207B0A202020202020202072657475726E2066';
wwv_flow_imp.g_varchar2_table(200):='616C73653B0A2020202020207D0A202020202020696620286D6F6465203D3D3D2027706172656E742729207B0A202020202020202076617220706172656E744C6F61646572203D20676574506172656E744C6F6164657228293B0A202020202020202069';
end;
/
begin
wwv_flow_imp.g_varchar2_table(201):='662028706172656E744C6F6164657229207B0A2020202020202020202073686F776E42794175746F203D20747275653B0A2020202020202020202064656C656761746564546F506172656E74203D20747275653B0A20202020202020202020636C656172';
wwv_flow_imp.g_varchar2_table(202):='54696D656F75742864656C617954696D6572293B0A202020202020202020206966202877616974203E203029207B0A20202020202020202020202064656C617954696D6572203D2073657454696D656F75742866756E6374696F6E202829207B20706172';
wwv_flow_imp.g_varchar2_table(203):='656E744C6F616465722E73686F7728293B207D2C2077616974293B0A202020202020202020207D20656C7365207B0A202020202020202020202020706172656E744C6F616465722E73686F7728293B0A202020202020202020207D0A2020202020202020';
wwv_flow_imp.g_varchar2_table(204):='202072657475726E20747275653B0A20202020202020207D0A202020202020202072657475726E2066616C73653B0A2020202020207D0A202020207D0A0A2020202073686F77496E7465726E616C286E756C6C2C206E756C6C2C20747275652C20776169';
wwv_flow_imp.g_varchar2_table(205):='74293B0A2020202072657475726E20747275653B0A20207D0A0A202066756E6374696F6E2073686F77286172672C2073756241726729207B0A20202020766172206F707473203D20747970656F6620617267203D3D3D2027737472696E6727203F207B20';
wwv_flow_imp.g_varchar2_table(206):='7469746C653A206172672C207375627469746C653A20737562417267207D203A2028617267207C7C207B7D293B0A20202020636C65617254696D656F7574287375626D6974477561726454696D6572293B0A2020202073686F77496E7465726E616C286F';
wwv_flow_imp.g_varchar2_table(207):='7074732C206E756C6C2C2066616C73652C206F7074732E64656C617920213D3D20756E646566696E6564203F206F7074732E64656C6179203A2030293B0A20207D0A0A202066756E6374696F6E20757064617465287469746C652C207375627469746C65';
wwv_flow_imp.g_varchar2_table(208):='29207B0A202020206966202864656C656761746564546F506172656E7429207B0A20202020202076617220706172656E744C6F61646572203D20676574506172656E744C6F6164657228293B0A20202020202069662028706172656E744C6F6164657229';
wwv_flow_imp.g_varchar2_table(209):='207B0A2020202020202020706172656E744C6F616465722E757064617465287469746C652C207375627469746C65293B0A2020202020207D0A20202020202072657475726E3B0A202020207D0A2020202069662028216F7665726C6179456C29207B0A20';
wwv_flow_imp.g_varchar2_table(210):='202020202072657475726E3B0A202020207D0A20202020636C656172496E74657276616C2873746174757354696D6572293B0A20202020696620287469746C6529207B0A2020202020207661722073456C203D206F7665726C6179456C2E717565727953';
wwv_flow_imp.g_varchar2_table(211):='656C6563746F7228272E706C2D73746174757327293B0A2020202020207661722074456C203D206F7665726C6179456C2E717565727953656C6563746F7228272E706C2D746F706261722D7465787427293B0A2020202020206966202873456C29207B20';
wwv_flow_imp.g_varchar2_table(212):='73456C2E74657874436F6E74656E74203D207469746C653B207D0A2020202020206966202874456C29207B2074456C2E74657874436F6E74656E74203D207469746C653B207D0A202020207D0A2020202069662028747970656F66207375627469746C65';
wwv_flow_imp.g_varchar2_table(213):='203D3D3D2027737472696E672729207B0A20202020202076617220737562456C203D206F7665726C6179456C2E717565727953656C6563746F7228272E706C2D73756227293B0A20202020202069662028737562456C29207B0A20202020202020207375';
wwv_flow_imp.g_varchar2_table(214):='62456C2E74657874436F6E74656E74203D207375627469746C653B0A2020202020202020737562456C2E7374796C652E646973706C6179203D207375627469746C65203F202727203A20276E6F6E65273B0A2020202020207D0A202020207D0A20207D0A';
wwv_flow_imp.g_varchar2_table(215):='0A202066756E6374696F6E20686964652829207B0A20202020636C65617254696D65727328293B0A202020206966202864656C656761746564546F506172656E7429207B0A20202020202064656C656761746564546F506172656E74203D2066616C7365';
wwv_flow_imp.g_varchar2_table(216):='3B0A20202020202076617220706172656E744C6F61646572203D20676574506172656E744C6F6164657228293B0A20202020202069662028706172656E744C6F6164657229207B0A2020202020202020706172656E744C6F616465722E6869646528293B';
wwv_flow_imp.g_varchar2_table(217):='0A2020202020207D0A202020207D0A2020202073686F776E42794175746F203D2066616C73653B0A2020202069662028646F632E626F647929207B0A202020202020646F632E626F64792E636C6173734C6973742E72656D6F76652827706C2D68696465';
wwv_flow_imp.g_varchar2_table(218):='2D617065782D7370696E6E657227293B0A202020207D0A20202020696620286F7665726C6179456C29207B0A2020202020206F7665726C6179456C2E636C6173734C6973742E72656D6F7665282769732D61637469766527293B0A2020202020206F7665';
wwv_flow_imp.g_varchar2_table(219):='726C6179456C2E636C6173734C6973742E72656D6F7665282773686F772D6573632D68696E7427293B0A202020207D0A20207D0A0A202066756E6374696F6E20697356697369626C652829207B0A2020202072657475726E202121286F7665726C617945';
wwv_flow_imp.g_varchar2_table(220):='6C202626206F7665726C6179456C2E636C6173734C6973742E636F6E7461696E73282769732D6163746976652729293B0A20207D0A0A202066756E6374696F6E207265736F6C7665546172676574732874617267657429207B0A20202020696620282174';
wwv_flow_imp.g_varchar2_table(221):='617267657429207B0A20202020202072657475726E205B5D3B0A202020207D0A2020202069662028747970656F6620746172676574203D3D3D2027737472696E672729207B0A202020202020766172206F7574203D205B5D3B0A20202020202076617220';
wwv_flow_imp.g_varchar2_table(222):='7061727473203D207461726765742E73706C697428272C27293B0A202020202020666F7220287661722069203D20303B2069203C2070617274732E6C656E6774683B20692B2B29207B0A202020202020202076617220746F6B656E203D2070617274735B';
wwv_flow_imp.g_varchar2_table(223):='695D2E7472696D28293B0A20202020202020206966202821746F6B656E29207B0A20202020202020202020636F6E74696E75653B0A20202020202020207D0A202020202020202076617220656C203D2028746F6B656E2E636861724174283029203D3D3D';
wwv_flow_imp.g_varchar2_table(224):='20272327207C7C20746F6B656E2E636861724174283029203D3D3D20272E27290A202020202020202020203F20646F632E717565727953656C6563746F7228746F6B656E290A202020202020202020203A20646F632E676574456C656D656E7442794964';
wwv_flow_imp.g_varchar2_table(225):='28746F6B656E293B0A202020202020202069662028656C29207B0A202020202020202020206F75742E7075736828656C293B0A20202020202020207D0A2020202020207D0A20202020202072657475726E206F75743B0A202020207D0A20202020696620';
wwv_flow_imp.g_varchar2_table(226):='287461726765742E6E6F646554797065203D3D3D203129207B0A20202020202072657475726E205B7461726765745D3B0A202020207D0A20202020696620287461726765742E6C656E67746829207B0A20202020202072657475726E2041727261792E70';
wwv_flow_imp.g_varchar2_table(227):='726F746F747970652E736C6963652E63616C6C28746172676574293B0A202020207D0A2020202072657475726E205B5D3B0A20207D0A0A202066756E6374696F6E2073686F77526567696F6E287461726765742C206F70747329207B0A20202020766172';
wwv_flow_imp.g_varchar2_table(228):='206E6F646573203D207265736F6C76655461726765747328746172676574293B0A20202020766172206F7074696F6E73203D206F707473207C7C207B7D3B0A20202020766172207374796C654E616D65203D20286F7074696F6E732E7374796C65202626';
wwv_flow_imp.g_varchar2_table(229):='206F7074696F6E732E7374796C6520213D3D2027696E686572697427290A2020202020203F206F7074696F6E732E7374796C650A2020202020203A20286366672E7374796C65203D3D3D2027746F7062617227203F20277370696E6E657227203A202863';
wwv_flow_imp.g_varchar2_table(230):='66672E7374796C65207C7C20276F726269742729293B0A20202020766172206772617068696355726C203D207265736F6C76654772617068696355726C286F7074696F6E732E6772617068696355726C20213D3D20756E646566696E6564203F206F7074';
wwv_flow_imp.g_varchar2_table(231):='696F6E732E6772617068696355726C203A206F7074696F6E732E6C6F676F55726C293B0A0A20202020666F7220287661722069203D20303B2069203C206E6F6465732E6C656E6774683B20692B2B29207B0A20202020202076617220686F7374203D206E';
wwv_flow_imp.g_varchar2_table(232):='6F6465735B695D3B0A202020202020686F73742E636C6173734C6973742E6164642827706C2D726567696F6E2D686F737427293B0A202020202020766172206F76203D20686F73742E717565727953656C6563746F7228273A73636F7065203E202E706C';
wwv_flow_imp.g_varchar2_table(233):='2D726567696F6E2D6F7665726C617927293B0A20202020202069662028216F7629207B0A20202020202020206F76203D20646F632E637265617465456C656D656E74282764697627293B0A20202020202020206F762E636C6173734E616D65203D202770';
wwv_flow_imp.g_varchar2_table(234):='6C2D726F6F7420706C2D726567696F6E2D6F7665726C61792069732D636F6D70616374273B0A20202020202020206F762E696E6E657248544D4C203D0A20202020202020202020273C64697620636C6173733D22706C2D63617264223E27202B0A202020';
wwv_flow_imp.g_varchar2_table(235):='202020202020202020273C64697620636C6173733D22706C2D76697375616C223E3C2F6469763E27202B0A202020202020202020202020273C64697620636C6173733D22706C2D737461747573223E3C2F6469763E27202B0A2020202020202020202020';
wwv_flow_imp.g_varchar2_table(236):='20273C64697620636C6173733D22706C2D737562223E3C2F6469763E27202B0A202020202020202020202020273C64697620636C6173733D22706C2D626172223E3C2F6469763E27202B0A20202020202020202020273C2F6469763E273B0A2020202020';
wwv_flow_imp.g_varchar2_table(237):='202020686F73742E617070656E644368696C64286F76293B0A2020202020207D0A0A2020202020206F762E7365744174747269627574652827646174612D7374796C65272C207374796C654E616D65293B0A2020202020206F762E636C6173734C697374';
wwv_flow_imp.g_varchar2_table(238):='2E746F67676C65282769732D6C7472272C2069734C74724D6F6465286F7074696F6E732E646972656374696F6E29293B0A2020202020206170706C795468656D65286F762C206F7074696F6E73293B0A20202020202072656E64657256697375616C286F';
wwv_flow_imp.g_varchar2_table(239):='762E717565727953656C6563746F7228272E706C2D76697375616C27292C207374796C654E616D652C206772617068696355726C293B0A0A202020202020766172207469746C65203D206F7074696F6E732E7469746C65207C7C206366672E7469746C65';
wwv_flow_imp.g_varchar2_table(240):='207C7C2044454641554C54532E7469746C653B0A20202020202076617220737562203D20747970656F66206F7074696F6E732E7375627469746C65203D3D3D2027737472696E6727203F206F7074696F6E732E7375627469746C65203A2027273B0A2020';
end;
/
begin
wwv_flow_imp.g_varchar2_table(241):='202020206F762E717565727953656C6563746F7228272E706C2D73746174757327292E74657874436F6E74656E74203D207469746C653B0A20202020202076617220737562456C203D206F762E717565727953656C6563746F7228272E706C2D73756227';
wwv_flow_imp.g_varchar2_table(242):='293B0A202020202020737562456C2E74657874436F6E74656E74203D207375623B0A202020202020737562456C2E7374796C652E646973706C6179203D20737562203F202727203A20276E6F6E65273B0A0A202020202020766F6964206F762E6F666673';
wwv_flow_imp.g_varchar2_table(243):='65744865696768743B0A2020202020206F762E636C6173734C6973742E616464282769732D61637469766527293B0A202020207D0A20207D0A0A202066756E6374696F6E2068696465526567696F6E2874617267657429207B0A20202020766172206E6F';
wwv_flow_imp.g_varchar2_table(244):='646573203D207265736F6C76655461726765747328746172676574293B0A20202020666F7220287661722069203D20303B2069203C206E6F6465732E6C656E6774683B20692B2B29207B0A202020202020766172206F76203D206E6F6465735B695D2E71';
wwv_flow_imp.g_varchar2_table(245):='7565727953656C6563746F7228273A73636F7065203E202E706C2D726567696F6E2D6F7665726C617927293B0A202020202020696620286F7629207B0A20202020202020206F762E636C6173734C6973742E72656D6F7665282769732D61637469766527';
wwv_flow_imp.g_varchar2_table(246):='293B0A2020202020207D0A202020207D0A20207D0A0A202066756E6374696F6E20617474616368526567696F6E287461726765742C206F70747329207B0A20202020696620282177696E2E61706578207C7C202177696E2E617065782E6A517565727929';
wwv_flow_imp.g_varchar2_table(247):='207B0A20202020202072657475726E3B0A202020207D0A20202020766172206E6F646573203D207265736F6C76655461726765747328746172676574293B0A20202020766172206F7074696F6E73203D206F707473207C7C207B7D3B0A20202020766172';
wwv_flow_imp.g_varchar2_table(248):='206D6F6465203D20537472696E67286F7074696F6E732E6D6F6465207C7C2027726567696F6E27292E746F4C6F7765724361736528293B0A0A20202020666F7220287661722069203D20303B2069203C206E6F6465732E6C656E6774683B20692B2B2920';
wwv_flow_imp.g_varchar2_table(249):='7B0A20202020202076617220656C203D206E6F6465735B695D3B0A20202020202069662028626F756E64526567696F6E7320262620626F756E64526567696F6E732E68617328656C2929207B0A2020202020202020636F6E74696E75653B0A2020202020';
wwv_flow_imp.g_varchar2_table(250):='207D0A20202020202069662028626F756E64526567696F6E7329207B0A2020202020202020626F756E64526567696F6E732E61646428656C293B0A2020202020207D0A2020202020202866756E6374696F6E2028726567696F6E456C29207B0A20202020';
wwv_flow_imp.g_varchar2_table(251):='20202020766172202472203D2077696E2E617065782E6A517565727928726567696F6E456C293B0A202020202020202024722E6F6E2827617065786265666F726572656672657368272C2066756E6374696F6E202829207B0A2020202020202020202069';
wwv_flow_imp.g_varchar2_table(252):='6620286D6F6465203D3D3D2027676C6F62616C2729207B0A20202020202020202020202073686F77286F7074696F6E73293B0A202020202020202020207D20656C7365207B0A20202020202020202020202073686F77526567696F6E28726567696F6E45';
wwv_flow_imp.g_varchar2_table(253):='6C2C206F7074696F6E73293B0A202020202020202020207D0A20202020202020207D293B0A202020202020202024722E6F6E282761706578616674657272656672657368272C2066756E6374696F6E202829207B0A20202020202020202020696620286D';
wwv_flow_imp.g_varchar2_table(254):='6F6465203D3D3D2027676C6F62616C2729207B0A2020202020202020202020206869646528293B0A202020202020202020207D20656C7365207B0A20202020202020202020202068696465526567696F6E28726567696F6E456C293B0A20202020202020';
wwv_flow_imp.g_varchar2_table(255):='2020207D0A20202020202020207D293B0A2020202020207D2928656C293B0A202020207D0A20207D0A0A202066756E6374696F6E20777261702870726F6D6973654F72466E2C206F70747329207B0A2020202073686F77286F707473293B0A2020202076';
wwv_flow_imp.g_varchar2_table(256):='617220703B0A20202020747279207B0A20202020202070203D20747970656F662070726F6D6973654F72466E203D3D3D202766756E6374696F6E27203F2070726F6D6973654F72466E2829203A2070726F6D6973654F72466E3B0A202020207D20636174';
wwv_flow_imp.g_varchar2_table(257):='6368202865727229207B0A2020202020206869646528293B0A2020202020207468726F77206572723B0A202020207D0A20202020696620287020262620747970656F6620702E616C77617973203D3D3D202766756E6374696F6E2729207B0A2020202020';
wwv_flow_imp.g_varchar2_table(258):='2072657475726E20702E616C776179732868696465293B0A202020207D0A20202020696620287020262620747970656F6620702E7468656E203D3D3D202766756E6374696F6E2729207B0A20202020202072657475726E20702E7468656E280A20202020';
wwv_flow_imp.g_varchar2_table(259):='2020202066756E6374696F6E202872657329207B206869646528293B2072657475726E207265733B207D2C0A202020202020202066756E6374696F6E202865727229207B206869646528293B207468726F77206572723B207D0A202020202020293B0A20';
wwv_flow_imp.g_varchar2_table(260):='2020207D0A202020206869646528293B0A2020202072657475726E20703B0A20207D0A0A202066756E6374696F6E20646148616E646C65722829207B0A2020202076617220616374203D20746869732E616374696F6E207C7C207B7D3B0A202020207661';
wwv_flow_imp.g_varchar2_table(261):='72206D6F6465203D20537472696E67286163742E6174747269627574653031207C7C2027494E495427292E746F55707065724361736528293B0A0A20202020696620286D6F6465203D3D3D2027494E49542729207B0A2020202020207661722070616765';
wwv_flow_imp.g_varchar2_table(262):='436667203D207B7D3B0A202020202020696620286163742E6174747269627574653032202626206163742E617474726962757465303220213D3D2027696E68657269742729207B20706167654366672E7472696767657273203D206163742E6174747269';
wwv_flow_imp.g_varchar2_table(263):='6275746530323B207D0A202020202020696620286163742E6174747269627574653033202626206163742E617474726962757465303320213D3D2027696E68657269742729207B20706167654366672E7374796C65203D206163742E6174747269627574';
wwv_flow_imp.g_varchar2_table(264):='6530333B207D0A202020202020696620286163742E6174747269627574653034202626206163742E617474726962757465303420213D3D2027696E68657269742729207B20706167654366672E6D6F64616C4D6F6465203D206163742E61747472696275';
wwv_flow_imp.g_varchar2_table(265):='746530343B207D0A202020202020696620286163742E617474726962757465303520213D3D20756E646566696E6564202626206163742E617474726962757465303520213D3D206E756C6C20262620537472696E67286163742E61747472696275746530';
wwv_flow_imp.g_varchar2_table(266):='35292E7472696D282920213D3D20272729207B0A2020202020202020706167654366672E73686F7744656C6179203D204D6174682E6D617828302C207061727365496E74286163742E61747472696275746530352C20313029207C7C2030293B0A202020';
wwv_flow_imp.g_varchar2_table(267):='2020207D0A202020202020696620286163742E617474726962757465303629207B20706167654366672E7469746C65203D206163742E61747472696275746530363B207D0A202020202020696620286163742E617474726962757465303729207B207061';
wwv_flow_imp.g_varchar2_table(268):='67654366672E7375627469746C65203D206163742E61747472696275746530373B207D0A202020202020696620286163742E617474726962757465303820262620537472696E67286163742E6174747269627574653038292E7472696D282929207B2070';
wwv_flow_imp.g_varchar2_table(269):='6167654366672E6D65737361676573203D20746F4C696E6573286163742E6174747269627574653038293B207D0A202020202020696620286163742E617474726962757465303929207B20706167654366672E696E74657276616C203D20706172736549';
wwv_flow_imp.g_varchar2_table(270):='6E74286163742E61747472696275746530392C20313029207C7C20313430303B207D0A202020202020696620286163742E617474726962757465313229207B0A2020202020202020696620286163742E6174747269627574653132203D3D3D20275F5F4E';
wwv_flow_imp.g_varchar2_table(271):='4F4E455F5F2729207B0A20202020202020202020706167654366672E67726170686963536F75726365203D20276E6F6E65273B0A20202020202020202020706167654366672E6772617068696355726C203D206E756C6C3B0A20202020202020207D2065';
wwv_flow_imp.g_varchar2_table(272):='6C736520696620286163742E6174747269627574653132203D3D3D20275F5F49434F4E5F5F2729207B0A20202020202020202020706167654366672E67726170686963536F75726365203D202769636F6E273B0A20202020202020202020706167654366';
wwv_flow_imp.g_varchar2_table(273):='672E6772617068696355726C203D206E756C6C3B0A20202020202020207D20656C736520696620286163742E6174747269627574653132203D3D3D20275F5F4C4F474F5F5F2729207B0A20202020202020202020706167654366672E6772617068696353';
wwv_flow_imp.g_varchar2_table(274):='6F75726365203D20276C6F676F273B0A20202020202020202020706167654366672E6772617068696355726C203D206E756C6C3B0A20202020202020207D20656C7365207B0A20202020202020202020706167654366672E67726170686963536F757263';
wwv_flow_imp.g_varchar2_table(275):='65203D2027637573746F6D273B0A20202020202020202020706167654366672E6772617068696355726C203D206163742E61747472696275746531323B0A20202020202020207D0A2020202020207D0A0A202020202020636F6E66696775726528706167';
wwv_flow_imp.g_varchar2_table(276):='65436667293B0A0A202020202020696620286163742E617474726962757465313020262620537472696E67286163742E6174747269627574653130292E7472696D282929207B0A2020202020202020617474616368526567696F6E286163742E61747472';
wwv_flow_imp.g_varchar2_table(277):='696275746531302C207B206D6F64653A2027726567696F6E27207D293B0A2020202020207D0A20202020202072657475726E3B0A202020207D0A0A20202020696620286D6F6465203D3D3D2027484944452729207B0A202020202020696620286163742E';
wwv_flow_imp.g_varchar2_table(278):='617474726962757465313020262620537472696E67286163742E6174747269627574653130292E7472696D282929207B0A202020202020202068696465526567696F6E286163742E6174747269627574653130293B0A2020202020207D0A202020202020';
wwv_flow_imp.g_varchar2_table(279):='6869646528293B0A20202020202072657475726E3B0A202020207D0A0A20202020696620286D6F6465203D3D3D20275550444154452729207B0A202020202020757064617465286163742E61747472696275746530362C206163742E6174747269627574';
wwv_flow_imp.g_varchar2_table(280):='653037293B0A20202020202072657475726E3B0A202020207D0A0A20202020696620286D6F6465203D3D3D20274154544143485F524547494F4E2729207B0A202020202020617474616368526567696F6E286163742E61747472696275746531302C207B';
end;
/
begin
wwv_flow_imp.g_varchar2_table(281):='0A20202020202020206D6F64653A206163742E6174747269627574653131207C7C2027726567696F6E272C0A20202020202020207374796C653A206163742E6174747269627574653033207C7C2027696E6865726974272C0A2020202020202020746974';
wwv_flow_imp.g_varchar2_table(282):='6C653A206163742E6174747269627574653036207C7C20756E646566696E65642C0A20202020202020207375627469746C653A206163742E6174747269627574653037207C7C20756E646566696E65642C0A20202020202020206772617068696355726C';
wwv_flow_imp.g_varchar2_table(283):='3A206163742E6174747269627574653132207C7C20756E646566696E65640A2020202020207D293B0A20202020202072657475726E3B0A202020207D0A0A20202020696620286D6F6465203D3D3D202753484F572729207B0A202020202020766172206F';
wwv_flow_imp.g_varchar2_table(284):='707473203D207B0A20202020202020207374796C653A206163742E6174747269627574653033207C7C2027696E6865726974272C0A202020202020202064656C61793A20286163742E617474726962757465303520213D3D20756E646566696E65642026';
wwv_flow_imp.g_varchar2_table(285):='26206163742E617474726962757465303520213D3D206E756C6C20262620537472696E67286163742E6174747269627574653035292E7472696D282920213D3D202727290A202020202020202020203F204D6174682E6D617828302C207061727365496E';
wwv_flow_imp.g_varchar2_table(286):='74286163742E61747472696275746530352C20313029207C7C2030290A202020202020202020203A20302C0A20202020202020207469746C653A206163742E6174747269627574653036207C7C20756E646566696E65642C0A2020202020202020737562';
wwv_flow_imp.g_varchar2_table(287):='7469746C653A206163742E6174747269627574653037207C7C20756E646566696E65642C0A20202020202020206D657373616765733A20746F4C696E6573286163742E6174747269627574653038292C0A2020202020202020696E74657276616C3A2070';
wwv_flow_imp.g_varchar2_table(288):='61727365496E74286163742E61747472696275746530392C20313029207C7C20756E646566696E65642C0A20202020202020206772617068696355726C3A206163742E6174747269627574653132207C7C20756E646566696E65640A2020202020207D3B';
wwv_flow_imp.g_varchar2_table(289):='0A202020202020696620286163742E617474726962757465313020262620537472696E67286163742E6174747269627574653130292E7472696D2829202626206163742E6174747269627574653131203D3D3D2027726567696F6E2729207B0A20202020';
wwv_flow_imp.g_varchar2_table(290):='2020202073686F77526567696F6E286163742E61747472696275746531302C206F707473293B0A2020202020207D20656C7365207B0A202020202020202073686F77286F707473293B0A2020202020207D0A202020207D0A20207D0A0A202066756E6374';
wwv_flow_imp.g_varchar2_table(291):='696F6E2069734163636570745868722873657474696E677329207B0A2020202072657475726E2021212873657474696E677320262620747970656F662073657474696E67732E75726C203D3D3D2027737472696E67272026262073657474696E67732E75';
wwv_flow_imp.g_varchar2_table(292):='726C2E696E6465784F6628277777765F666C6F772E616363657074272920213D3D202D31293B0A20207D0A0A202066756E6374696F6E206973417070416A61785868722873657474696E677329207B0A20202020696620282173657474696E6773207C7C';
wwv_flow_imp.g_varchar2_table(293):='20747970656F662073657474696E67732E75726C20213D3D2027737472696E6727207C7C2073657474696E67732E75726C2E696E6465784F6628277777765F666C6F772E616A61782729203D3D3D202D3129207B0A20202020202072657475726E206661';
wwv_flow_imp.g_varchar2_table(294):='6C73653B0A202020207D0A202020207661722064617461203D20747970656F662073657474696E67732E64617461203D3D3D2027737472696E6727203F2073657474696E67732E64617461203A2027273B0A202020206966202864617461202626206D61';
wwv_flow_imp.g_varchar2_table(295):='746368657349676E6F72656428646174612929207B0A20202020202072657475726E2066616C73653B0A202020207D0A202020206966202869734F707465644F757428646F632E616374697665456C656D656E7429207C7C206C617374436C69636B6564';
wwv_flow_imp.g_varchar2_table(296):='4F70744F757429207B0A20202020202072657475726E2066616C73653B0A202020207D0A2020202072657475726E20747275653B0A20207D0A0A202066756E6374696F6E2070617273654A736F6E526573706F6E73652878687229207B0A202020206966';
wwv_flow_imp.g_varchar2_table(297):='20282178687229207B0A20202020202072657475726E206E756C6C3B0A202020207D0A20202020696620287868722E726573706F6E73654A534F4E20262620747970656F66207868722E726573706F6E73654A534F4E203D3D3D20276F626A6563742729';
wwv_flow_imp.g_varchar2_table(298):='207B0A20202020202072657475726E207868722E726573706F6E73654A534F4E3B0A202020207D0A2020202069662028747970656F66207868722E726573706F6E736554657874203D3D3D2027737472696E6727202626207868722E726573706F6E7365';
wwv_flow_imp.g_varchar2_table(299):='546578742E7472696D282929207B0A202020202020747279207B0A202020202020202072657475726E204A534F4E2E7061727365287868722E726573706F6E736554657874293B0A2020202020207D20636174636820285F65727229207B0A2020202020';
wwv_flow_imp.g_varchar2_table(300):='20202072657475726E206E756C6C3B0A2020202020207D0A202020207D0A2020202072657475726E206E756C6C3B0A20207D0A0A202066756E6374696F6E2077726170417065784572726F72732829207B0A20202020696620286572726F727357726170';
wwv_flow_imp.g_varchar2_table(301):='70656429207B0A20202020202072657475726E3B0A202020207D0A202020206966202877696E2E617065782026262077696E2E617065782E6D65737361676520262620747970656F662077696E2E617065782E6D6573736167652E73686F774572726F72';
wwv_flow_imp.g_varchar2_table(302):='73203D3D3D202766756E6374696F6E2729207B0A2020202020206572726F727357726170706564203D20747275653B0A202020202020766172206F726967203D2077696E2E617065782E6D6573736167652E73686F774572726F72733B0A202020202020';
wwv_flow_imp.g_varchar2_table(303):='77696E2E617065782E6D6573736167652E73686F774572726F7273203D2066756E6374696F6E202829207B0A20202020202020206966202873686F776E42794175746F29207B0A202020202020202020206869646528293B0A20202020202020207D0A20';
wwv_flow_imp.g_varchar2_table(304):='2020202020202072657475726E206F7269672E6170706C7928746869732C20617267756D656E7473293B0A2020202020207D3B0A202020207D0A20207D0A0A202066756E6374696F6E2077726170417065784E61762829207B0A20202020696620286E61';
wwv_flow_imp.g_varchar2_table(305):='765772617070656429207B0A20202020202072657475726E3B0A202020207D0A202020206966202877696E2E617065782026262077696E2E617065782E6E617669676174696F6E20262620747970656F662077696E2E617065782E6E617669676174696F';
wwv_flow_imp.g_varchar2_table(306):='6E2E7265646972656374203D3D3D202766756E6374696F6E2729207B0A2020202020206E617657726170706564203D20747275653B0A202020202020766172206F726967203D2077696E2E617065782E6E617669676174696F6E2E72656469726563743B';
wwv_flow_imp.g_varchar2_table(307):='0A20202020202077696E2E617065782E6E617669676174696F6E2E7265646972656374203D2066756E6374696F6E202870576865726529207B0A202020202020202069662028697354726967676572456E61626C656428276E6176272920262620216C61';
wwv_flow_imp.g_varchar2_table(308):='7374436C69636B65644F70744F7574202626202173686F756C64536B697055726C287057686572652929207B0A20202020202020202020747269676765724175746F28293B0A20202020202020207D0A202020202020202072657475726E206F7269672E';
wwv_flow_imp.g_varchar2_table(309):='6170706C7928746869732C20617267756D656E7473293B0A2020202020207D3B0A202020207D0A20207D0A0A202066756E6374696F6E2062696E644D61726B6564526567696F6E732829207B0A20202020766172206C6F63616C4E6F646573203D20646F';
wwv_flow_imp.g_varchar2_table(310):='632E717565727953656C6563746F72416C6C28272E6A732D706172732D6C6F6164657227293B0A20202020696620286C6F63616C4E6F6465732E6C656E67746829207B0A202020202020617474616368526567696F6E286C6F63616C4E6F6465732C207B';
wwv_flow_imp.g_varchar2_table(311):='206D6F64653A2027726567696F6E27207D293B0A202020207D0A2020202076617220676C6F62616C4E6F646573203D20646F632E717565727953656C6563746F72416C6C28272E6A732D706172732D6C6F616465722D676C6F62616C27293B0A20202020';
wwv_flow_imp.g_varchar2_table(312):='69662028676C6F62616C4E6F6465732E6C656E67746829207B0A202020202020617474616368526567696F6E28676C6F62616C4E6F6465732C207B206D6F64653A2027676C6F62616C27207D293B0A202020207D0A20207D0A0A202066756E6374696F6E';
wwv_flow_imp.g_varchar2_table(313):='20696E6974486F6F6B732829207B0A2020202069662028686F6F6B73426F756E6429207B0A20202020202072657475726E3B0A202020207D0A20202020686F6F6B73426F756E64203D20747275653B0A2020202077726170417065784572726F72732829';
wwv_flow_imp.g_varchar2_table(314):='3B0A2020202077726170417065784E617628293B0A2020202062696E644D61726B6564526567696F6E7328293B0A0A20202020646F632E6164644576656E744C697374656E65722827636C69636B272C2066756E6374696F6E2028657629207B0A202020';
wwv_flow_imp.g_varchar2_table(315):='2020206C617374436C69636B65644F70744F7574203D2069734F707465644F75742865762E746172676574293B0A202020207D2C2074727565293B0A0A20202020646F632E6164644576656E744C697374656E657228276B6579646F776E272C2066756E';
wwv_flow_imp.g_varchar2_table(316):='6374696F6E2028657629207B0A2020202020206966202865762E6B6579203D3D3D20274573636170652720262620697356697369626C652829202626207061727365496E74286366672E6661696C536166655365636F6E64732C20313029203E20302920';
wwv_flow_imp.g_varchar2_table(317):='7B0A202020202020202069662028446174652E6E6F772829202D2073686F776E4174203E3D203132303029207B0A202020202020202020206869646528293B0A20202020202020207D0A2020202020207D0A202020207D293B0A0A20202020646F632E61';
wwv_flow_imp.g_varchar2_table(318):='64644576656E744C697374656E65722827636C69636B272C2066756E6374696F6E2028657629207B0A2020202020206966202821697354726967676572456E61626C656428276E61762729207C7C2065762E64656661756C7450726576656E7465642920';
wwv_flow_imp.g_varchar2_table(319):='7B0A202020202020202072657475726E3B0A2020202020207D0A2020202020206966202865762E627574746F6E20213D3D2030207C7C2065762E6D6574614B6579207C7C2065762E6374726C4B6579207C7C2065762E73686966744B6579207C7C206576';
wwv_flow_imp.g_varchar2_table(320):='2E616C744B657929207B0A202020202020202072657475726E3B0A2020202020207D0A20202020202076617220746172676574203D2065762E7461726765743B0A2020202020206966202821746172676574207C7C20217461726765742E636C6F736573';
end;
/
begin
wwv_flow_imp.g_varchar2_table(321):='7429207B0A202020202020202072657475726E3B0A2020202020207D0A202020202020696620287461726765742E636C6F7365737428272361706578446576546F6F6C6261722C205B646174612D6E6F2D6C6F616465725D2C202E6A732D6E6F2D6C6F61';
wwv_flow_imp.g_varchar2_table(322):='6465722C202E612D54726565566965772D746F67676C65272929207B0A202020202020202072657475726E3B0A2020202020207D0A202020202020766172206C696E6B203D207461726765742E636C6F736573742827615B687265665D27293B0A202020';
wwv_flow_imp.g_varchar2_table(323):='20202069662028216C696E6B207C7C206C696E6B2E6861734174747269627574652827646F776E6C6F6164272929207B0A202020202020202072657475726E3B0A2020202020207D0A202020202020766172206C696E6B546172676574203D20286C696E';
wwv_flow_imp.g_varchar2_table(324):='6B2E67657441747472696275746528277461726765742729207C7C202727292E746F4C6F7765724361736528293B0A202020202020696620286C696E6B546172676574202626206C696E6B54617267657420213D3D20275F73656C662729207B0A202020';
wwv_flow_imp.g_varchar2_table(325):='202020202072657475726E3B0A2020202020207D0A2020202020207661722068726566203D206C696E6B2E6765744174747269627574652827687265662729207C7C2027273B0A2020202020206966202873686F756C64536B697055726C286872656629';
wwv_flow_imp.g_varchar2_table(326):='29207B0A202020202020202072657475726E3B0A2020202020207D0A202020202020747279207B0A2020202020202020766172207265736F6C766564203D206E65772055524C28687265662C2077696E2E6C6F636174696F6E2E68726566293B0A202020';
wwv_flow_imp.g_varchar2_table(327):='2020202020696620287265736F6C7665642E6F726967696E20213D3D2077696E2E6C6F636174696F6E2E6F726967696E29207B0A2020202020202020202072657475726E3B0A20202020202020207D0A2020202020202020696620287265736F6C766564';
wwv_flow_imp.g_varchar2_table(328):='2E706174686E616D65203D3D3D2077696E2E6C6F636174696F6E2E706174686E616D652026260A2020202020202020202020207265736F6C7665642E736561726368203D3D3D2077696E2E6C6F636174696F6E2E73656172636829207B0A202020202020';
wwv_flow_imp.g_varchar2_table(329):='2020202072657475726E3B0A20202020202020207D0A2020202020207D20636174636820285F65727229207B0A202020202020202072657475726E3B0A2020202020207D0A202020202020747269676765724175746F28293B0A202020207D2C2066616C';
wwv_flow_imp.g_varchar2_table(330):='7365293B0A0A202020206966202877696E2E617065782026262077696E2E617065782E6A517565727929207B0A2020202020207661722024646F63203D2077696E2E617065782E6A517565727928646F63293B0A0A20202020202024646F632E6F6E2827';
wwv_flow_imp.g_varchar2_table(331):='617065786265666F7265706167657375626D6974272C2066756E6374696F6E202865762C207265717565737429207B0A202020202020202077726170417065784572726F727328293B0A202020202020202077726170417065784E617628293B0A202020';
wwv_flow_imp.g_varchar2_table(332):='20202020206966202821697354726967676572456E61626C656428277375626D69742729207C7C2073686F756C64536B69705265717565737428726571756573742929207B0A2020202020202020202072657475726E3B0A20202020202020207D0A2020';
wwv_flow_imp.g_varchar2_table(333):='2020202020206966202865762026262065762E697344656661756C7450726576656E7465642026262065762E697344656661756C7450726576656E746564282929207B0A2020202020202020202072657475726E3B0A20202020202020207D0A0A202020';
wwv_flow_imp.g_varchar2_table(334):='2020202020636C65617254696D656F7574287375626D6974477561726454696D6572293B0A20202020202020206966202821747269676765724175746F282929207B0A2020202020202020202072657475726E3B0A20202020202020207D0A0A20202020';
wwv_flow_imp.g_varchar2_table(335):='202020207375626D6974477561726454696D6572203D2073657454696D656F75742866756E6374696F6E202829207B0A202020202020202020206966202873686F776E42794175746F2026262061637469766541636365707458687273203D3D3D203020';
wwv_flow_imp.g_varchar2_table(336):='26262068617356616C69646174696F6E4572726F7273282929207B0A2020202020202020202020206869646528293B0A202020202020202020207D0A20202020202020207D2C20313430293B0A2020202020207D293B0A0A20202020202024646F632E6F';
wwv_flow_imp.g_varchar2_table(337):='6E2827616A617853656E64272C2066756E6374696F6E20285F65762C205F7868722C2073657474696E677329207B0A20202020202020206966202869734163636570745868722873657474696E67732929207B0A20202020202020202020616374697665';
wwv_flow_imp.g_varchar2_table(338):='41636365707458687273202B3D20313B0A2020202020202020202072657475726E3B0A20202020202020207D0A202020202020202069662028697354726967676572456E61626C65642827616A61782729202626206973417070416A6178586872287365';
wwv_flow_imp.g_varchar2_table(339):='7474696E67732929207B0A20202020202020202020616374697665416A617858687273202B3D20313B0A2020202020202020202069662028616374697665416A617858687273203D3D3D20312026262021697356697369626C65282929207B0A20202020';
wwv_flow_imp.g_varchar2_table(340):='2020202020202020747269676765724175746F28293B0A202020202020202020207D0A20202020202020207D0A2020202020207D293B0A0A20202020202024646F632E6F6E2827616A61784572726F72272C2066756E6374696F6E20285F65762C205F78';
wwv_flow_imp.g_varchar2_table(341):='68722C2073657474696E677329207B0A20202020202020206966202869734163636570745868722873657474696E67732929207B0A2020202020202020202061637469766541636365707458687273203D204D6174682E6D617828302C20616374697665';
wwv_flow_imp.g_varchar2_table(342):='41636365707458687273202D2031293B0A202020202020202020206966202873686F776E42794175746F29207B0A2020202020202020202020206869646528293B0A202020202020202020207D0A2020202020202020202072657475726E3B0A20202020';
wwv_flow_imp.g_varchar2_table(343):='202020207D0A20202020202020206966202873657474696E677320262620747970656F662073657474696E67732E75726C203D3D3D2027737472696E67272026262073657474696E67732E75726C2E696E6465784F6628277777765F666C6F772E616A61';
wwv_flow_imp.g_varchar2_table(344):='78272920213D3D202D3129207B0A20202020202020202020616374697665416A617858687273203D204D6174682E6D617828302C20616374697665416A617858687273202D2031293B0A2020202020202020202069662028616374697665416A61785868';
wwv_flow_imp.g_varchar2_table(345):='7273203D3D3D20302026262061637469766541636365707458687273203D3D3D20302026262073686F776E42794175746F29207B0A2020202020202020202020206869646528293B0A202020202020202020207D0A20202020202020207D0A2020202020';
wwv_flow_imp.g_varchar2_table(346):='207D293B0A0A20202020202024646F632E6F6E2827616A6178436F6D706C657465272C2066756E6374696F6E20285F65762C207868722C2073657474696E677329207B0A20202020202020206966202869734163636570745868722873657474696E6773';
wwv_flow_imp.g_varchar2_table(347):='2929207B0A2020202020202020202061637469766541636365707458687273203D204D6174682E6D617828302C2061637469766541636365707458687273202D2031293B0A20202020202020202020696620282173686F776E42794175746F29207B0A20';
wwv_flow_imp.g_varchar2_table(348):='202020202020202020202072657475726E3B0A202020202020202020207D0A2020202020202020202069662028786872202626207868722E737461747573203E3D2034303029207B0A2020202020202020202020206869646528293B0A20202020202020';
wwv_flow_imp.g_varchar2_table(349):='202020202072657475726E3B0A202020202020202020207D0A202020202020202020207661722064617461203D2070617273654A736F6E526573706F6E736528786872293B0A2020202020202020202069662028216461746129207B0A20202020202020';
wwv_flow_imp.g_varchar2_table(350):='20202020206869646528293B0A20202020202020202020202072657475726E3B0A202020202020202020207D0A2020202020202020202076617220686173457272203D202841727261792E6973417272617928646174612E6572726F7273292026262064';
wwv_flow_imp.g_varchar2_table(351):='6174612E6572726F72732E6C656E677468203E203029207C7C202121646174612E6572726F723B0A2020202020202020202069662028686173457272207C7C202821646174612E726564697265637455524C2026262021646174612E6469616C6F672929';
wwv_flow_imp.g_varchar2_table(352):='207B0A2020202020202020202020206869646528293B0A20202020202020202020202072657475726E3B0A202020202020202020207D0A2020202020202020202069662028646174612E6469616C6F6729207B0A202020202020202020202020636C6561';
wwv_flow_imp.g_varchar2_table(353):='7254696D656F7574287375626D6974477561726454696D6572293B0A2020202020202020202020207375626D6974477561726454696D6572203D2073657454696D656F75742866756E6374696F6E202829207B0A20202020202020202020202020206966';
wwv_flow_imp.g_varchar2_table(354):='202873686F776E42794175746F29207B0A202020202020202020202020202020206869646528293B0A20202020202020202020202020207D0A2020202020202020202020207D2C20343530293B0A202020202020202020207D0A20202020202020202020';
wwv_flow_imp.g_varchar2_table(355):='72657475726E3B0A20202020202020207D0A0A20202020202020206966202873657474696E677320262620747970656F662073657474696E67732E75726C203D3D3D2027737472696E67272026262073657474696E67732E75726C2E696E6465784F6628';
wwv_flow_imp.g_varchar2_table(356):='277777765F666C6F772E616A6178272920213D3D202D3129207B0A20202020202020202020616374697665416A617858687273203D204D6174682E6D617828302C20616374697665416A617858687273202D2031293B0A20202020202020202020696620';
wwv_flow_imp.g_varchar2_table(357):='28616374697665416A617858687273203D3D3D20302026262061637469766541636365707458687273203D3D3D20302026262073686F776E42794175746F29207B0A2020202020202020202020206869646528293B0A202020202020202020207D0A2020';
wwv_flow_imp.g_varchar2_table(358):='2020202020207D0A2020202020207D293B0A0A20202020202024646F632E6F6E2827617065786166746572636C6F73656469616C6F67272C2066756E6374696F6E202829207B0A20202020202020206966202873686F776E42794175746F29207B0A2020';
wwv_flow_imp.g_varchar2_table(359):='20202020202020206869646528293B0A20202020202020207D0A2020202020207D293B0A202020207D0A0A2020202077696E2E6164644576656E744C697374656E657228277061676573686F77272C2068696465293B0A2020202077696E2E6164644576';
wwv_flow_imp.g_varchar2_table(360):='656E744C697374656E657228277061676568696465272C2068696465293B0A20207D0A0A202069662028646F632E72656164795374617465203D3D3D20276C6F6164696E672729207B0A20202020646F632E6164644576656E744C697374656E65722827';
end;
/
begin
wwv_flow_imp.g_varchar2_table(361):='444F4D436F6E74656E744C6F61646564272C20696E6974486F6F6B73293B0A20207D20656C7365207B0A20202020696E6974486F6F6B7328293B0A20207D0A0A202077696E2E506172734C6F61646572203D207B0A2020202076657273696F6E3A202731';
wwv_flow_imp.g_varchar2_table(362):='2E312E30272C0A20202020636F6E6669677572653A20636F6E6669677572652C0A2020202073686F773A2073686F772C0A202020207570646174653A207570646174652C0A20202020686964653A20686964652C0A2020202073686F77526567696F6E3A';
wwv_flow_imp.g_varchar2_table(363):='2073686F77526567696F6E2C0A2020202068696465526567696F6E3A2068696465526567696F6E2C0A20202020617474616368526567696F6E3A20617474616368526567696F6E2C0A20202020777261703A20777261702C0A2020202069735669736962';
wwv_flow_imp.g_varchar2_table(364):='6C653A20697356697369626C652C0A20202020646148616E646C65723A20646148616E646C65720A20207D3B0A7D292877696E646F772C20646F63756D656E74293B0A';
end;
/
begin
wwv_flow_imp_shared.create_plugin_file(
 p_id=>wwv_flow_imp.id(934200100100003002)
,p_plugin_id=>wwv_flow_imp.id(934200100100000001)
,p_file_name=>'pars-loader.js'
,p_mime_type=>'application/javascript'
,p_file_charset=>'utf-8'
,p_file_content=>wwv_flow_imp.varchar2_to_blob(wwv_flow_imp.g_varchar2_table)
);
end;
/
prompt --application/end_environment
begin
wwv_flow_imp.import_end(p_auto_install_sup_obj => nvl(wwv_flow_application_install.get_auto_install_sup_obj, false)
);
commit;
end;
/
set verify on feedback on define on
prompt  ...done
