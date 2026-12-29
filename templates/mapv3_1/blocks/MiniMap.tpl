{*
 * $Revision: 1264 $
 * Read this before changing templates!  http://codex.gallery2.org/Gallery2:Editing_Templates
 *}
{* Set defaults *}
{assign var=viewL10domain value="themes_bootstrap_matrix"}
{if !isset($item)}{assign var=item value=$theme.item}{/if}
{if !isset($mapHeight)}{assign var=mapHeight value=150}{/if}
{if !isset($mapWidth)}{assign var=mapWidth value="100%"}{/if}
{if !isset($mapType)}{assign var=mapType value=3}{/if}
{if !isset($showControls)}{assign var=showControls value=false}{/if}

{g->callback type="mapv3.MiniMap" itemId=$item.id albumMarker=$albumMarker|default:true albumItems=$albumItems|default:2 useParentCoords=$useParentCoords|default:false}
{if !empty($block.mapv3.MiniMap) and !(empty($block.mapv3.MiniMap.mapCenter) and empty($block.mapv3.MiniMap.markers))}
    <div class="{$class} clearfix">
        {assign var=miniMapCoords value=$block.mapv3.MiniMap.mapCenter}
        {if empty($miniMapCoords) and !empty($block.mapv3.MiniMap.markers)}
            {foreach from=$block.mapv3.MiniMap.markers item=miniMapMarker name=miniMapMarkers}
                {if $smarty.foreach.miniMapMarkers.first}
                    {assign var=miniMapCoords value=$miniMapMarker.GPS}
                {/if}
            {/foreach}
        {/if}
        {if $block.mapv3.MiniMap.blockNum == 1}{* Only include Leaflet once *}
            <link rel="stylesheet"
                  href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"
                  integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY="
                  crossorigin="">
            <script type="text/javascript"
                    src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"
                    integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo="
                    crossorigin=""></script>
        {/if}
        <script type="text/javascript">
            //<![CDATA[
            {* Append the blockNum to the function name to make it unique in the document *}
            function load_map_{$block.mapv3.MiniMap.blockNum}() {ldelim}
                if (window.mapv3MiniMapLoaded_{$block.mapv3.MiniMap.blockNum}) {ldelim}
                    return;
                {rdelim}
                if (typeof L === "undefined") {ldelim}
                    return;
                {rdelim}
                window.mapv3MiniMapLoaded_{$block.mapv3.MiniMap.blockNum} = true;

                var map = L.map("minimap-{$block.mapv3.MiniMap.blockNum}", {ldelim}
                    zoomControl: {if $showControls}true{else}false{/if}
                {rdelim});

                L.tileLayer("https://{ldelim}s{rdelim}.tile.openstreetmap.org/{ldelim}z{rdelim}/{ldelim}x{rdelim}/{ldelim}y{rdelim}.png", {ldelim}
                    maxZoom: 19,
                    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                {rdelim}).addTo(map);

                {* Set up all the icons for the markers *}
                var marker_icons = {ldelim}{rdelim};
                {foreach from=$block.mapv3.MiniMap.markerIcons key=iconName item=icon}
                marker_icons["{$iconName}"] = {ldelim}
                    icon: "{$icon.imgUrl}",
                    iconSize: [{$icon.width}, {$icon.height}],
                    iconAnchor: [{$icon.width}/2, {$icon.height}]
                {rdelim};
                {/foreach}

                {if !empty($block.mapv3.MiniMap.mapCenter)}
                map.setView([{$block.mapv3.MiniMap.mapCenter}], {$block.mapv3.MiniMap.mapZoom});
                {else}
                var autoCenterBounds = L.latLngBounds([]);
                var maxZoom = 0;
                {/if}

                {* Now create and add the markers to the map *}
                {foreach from=$block.mapv3.MiniMap.markers item=marker}
                var markerCoords = [{$marker.GPS}];
                {if empty($block.mapv3.MiniMap.mapCenter)}
                {if isset($marker.ZoomLevel)}
                {* Get the maximum zoom to prevent a useless super-zoomed-in view. *}
                maxZoom = Math.max(maxZoom, {$marker.ZoomLevel});
                {/if}
                autoCenterBounds.extend(markerCoords);
                {/if}
                L.marker(markerCoords, {ldelim}
                    icon: L.icon({ldelim}
                        iconUrl: marker_icons["{$marker.icon}"].icon,
                        iconSize: marker_icons["{$marker.icon}"].iconSize,
                        iconAnchor: marker_icons["{$marker.icon}"].iconAnchor
                    {rdelim}),
                    title: "{$marker.title|escape:'javascript'}"
                {rdelim}).addTo(map);
                {/foreach}

                {if empty($block.mapv3.MiniMap.mapCenter)}
                if (maxZoom > 0) {ldelim}
                    map.fitBounds(autoCenterBounds, {ldelim}maxZoom: maxZoom{rdelim});
                {rdelim} else {ldelim}
                    map.fitBounds(autoCenterBounds);
                {rdelim}
                {/if}
            {rdelim}

            function mapv3ShowMiniMap_{$block.mapv3.MiniMap.blockNum}(button) {ldelim}
                if (window.mapv3MiniMapLoaded_{$block.mapv3.MiniMap.blockNum} || typeof L === "undefined") {ldelim}
                    return;
                {rdelim}
                var container = document.getElementById("minimap-{$block.mapv3.MiniMap.blockNum}");
                if (!container) {ldelim}
                    return;
                {rdelim}
                button.style.display = "none";
                container.style.display = "block";
                load_map_{$block.mapv3.MiniMap.blockNum}();
            {rdelim}
            //]]>
        </script>

        <style>
            .gallery-google-map-wrapper {ldelim}
            {rdelim}
            .gallery-google-map-container {ldelim}
                border:1px solid black;
                display: none;
                height: {$mapHeight}px;
                max-height: 100%;
            {rdelim}
        </style>

        <div class="gallery-google-map-wrapper">
            <div class="block-expandable-header">
                {capture name=itemTranslation}
                    {g->text text=$block.mapv3.MiniMap.ItemType}
                {/capture}
                <h3>{g->text text="%s Location Map" arg1=$smarty.capture.itemTranslation}</h3>
            </div>
            {if !empty($miniMapCoords)}
                <div class="mapv3-minimap-coordinates">
                    <span>{g->text text="Coordinates"}:</span>
                    <strong>{$miniMapCoords|escape}</strong>
                </div>
            {/if}
            <button type="button" class="mapv3-minimap-show"
                    onclick="mapv3ShowMiniMap_{$block.mapv3.MiniMap.blockNum}(this)">
                {g->text text="Map"}
            </button>
            <div id="minimap-{$block.mapv3.MiniMap.blockNum}" class="MiniGMap block-expandable-content gallery-google-map-container"></div>
        </div>
    </div>
{/if}
