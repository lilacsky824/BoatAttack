Shader "BoatAttack/Water"
{
	Properties
	{
		_BumpScale("Detail Wave Amount", Range(0, 2)) = 0.2//fine detail multiplier
		_FoamScale("Foam Scale", Range(0, 4)) = 0.2//fine detail multiplier
		_Reflection("Reflection Intensity", Range(0, 2)) = 0.1
		_ReflectionRoughness("Reflection Roughness", Range(0, 1)) = 0.5
		_Density("Density", Range(0, 8)) = 0.5
		_ShadowIntensity("Shadow Intensity", Range(0, 1)) = 0.5
		_DitherPattern ("Dithering Pattern", 2D) = "bump" {}
		[Toggle(_STATIC_SHADER)] _Static ("Static", Float) = 0
		[KeywordEnum(Off, SSS, Refraction, Reflection, Normal, Fresnel, WaterEffects, Foam, WaterDepth)] _Debug ("Debug mode", Float) = 0
	}
	SubShader
	{
		Tags { "RenderType"="Transparent" "Queue"="Transparent-100" "RenderPipeline" = "UniversalPipeline" }
		ZWrite On

		Pass
		{
			Name "WaterShading"
			Tags{"LightMode" = "UniversalForward"}

			HLSLPROGRAM
			#pragma prefer_hlslcc gles
			/////////////////SHADER FEATURES//////////////////
			#pragma shader_feature _REFLECTION_CUBEMAP _REFLECTION_PROBES _REFLECTION_PLANARREFLECTION
			#pragma multi_compile _ USE_STRUCTURED_BUFFER
			#pragma multi_compile _ _STATIC_SHADER
			#pragma shader_feature _DEBUG_OFF _DEBUG_SSS _DEBUG_REFRACTION _DEBUG_REFLECTION _DEBUG_NORMAL _DEBUG_FRESNEL _DEBUG_WATEREFFECTS _DEBUG_FOAM _DEBUG_WATERDEPTH

			// -------------------------------------
            // Lightweight Pipeline keywords
            #pragma multi_compile _ _EXPOSURE
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _ADDITIONAL_LIGHT_SHADOWS
            #pragma multi_compile _ _SHADOWS_SOFT
            #pragma multi_compile_fragment _ _SHADOWS_PCSS

            // -------------------------------------
            // Reflection probe atlas / Forward+ + Screen Space Reflection support.
            // The 5-arg GlossyEnvironmentReflection needs these declared so URP can
            // route reflections through the probe atlas and blend SSR in.
            #pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
            #pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
            #pragma multi_compile_fragment _ _REFLECTION_PROBE_ATLAS
            #pragma multi_compile_fragment _ _SCREEN_SPACE_REFLECTION
            #pragma multi_compile_fragment _ _SCREEN_SPACE_IRRADIANCE
            #pragma multi_compile _ _CLUSTER_LIGHT_LOOP

			//--------------------------------------
            // GPU Instancing
            #pragma multi_compile_instancing
            #pragma multi_compile_fog

			////////////////////INCLUDES//////////////////////
			#include "WaterCommon.hlsl"

			//non-tess
			#pragma vertex WaterVertex
			#pragma fragment WaterFragment

			ENDHLSL
		}

		// Screen Space Reflection reads the water surface from here when its mode is "Opaques And Transparents"
		Pass
		{
			Name "DepthNormals"
			Tags{"LightMode" = "DepthNormals"}

			ZWrite On

			HLSLPROGRAM
			#pragma multi_compile _ USE_STRUCTURED_BUFFER
			#pragma multi_compile _ _STATIC_SHADER
			#pragma multi_compile_fragment _ _WRITE_SMOOTHNESS
			#pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT
			#pragma multi_compile_instancing

			#define WATER_DEPTH_NORMALS_PASS
			#include "WaterCommon.hlsl"

			#pragma vertex WaterVertex
			#pragma fragment WaterDepthNormalsFragment

			ENDHLSL
		}
	}
	FallBack "Hidden/InternalErrorShader"
}
