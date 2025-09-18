#include "../ejs.h"
#include <stdint.h>
#include <stdlib.h>

// Función auxiliar para contar casos por nivel
size_t contar_casos_por_nivel(caso_t* arreglo_casos, size_t largo, uint32_t nivel) {
	size_t contador = 0;

	for (uint32_t i = 0; i < largo; i++) {
		caso_t caso = arreglo_casos[i];
		usuario_t* usuario = caso.usuario;
		if (usuario->nivel == nivel)
			contador++;
	}
 
	return contador;
}


segmentacion_t* segmentar_casos(caso_t* arreglo_casos, int largo) {
	size_t count_l0 = contar_casos_por_nivel(arreglo_casos, (size_t)largo, 0);
	size_t count_l1 = contar_casos_por_nivel(arreglo_casos, (size_t)largo, 1);
	size_t count_l2 = contar_casos_por_nivel(arreglo_casos, (size_t)largo, 2);

	caso_t *casos_l0, *casos_l1, *casos_l2;
	casos_l0 = casos_l1 = casos_l2 = NULL;

	if (count_l0)
		casos_l0 = (caso_t*)malloc(count_l0*sizeof(caso_t));
	if (count_l1)
		casos_l1 = (caso_t*)malloc(count_l1*sizeof(caso_t));
	if (count_l2)
		casos_l2 = (caso_t*)malloc(count_l2*sizeof(caso_t));
	
	// indices por nivel para meterlos en el array de a uno en una sola pasada
	size_t i0 = 0;
	size_t i1 = 0;
	size_t i2 = 0;

	for (int i = 0; i < largo; i++) {
		uint32_t nivel;
		caso_t caso = arreglo_casos[i];
		usuario_t* usuario = caso.usuario;
		switch (usuario->nivel) {
			case 0:
				casos_l0[i0] = caso;
				i0++;
				break;
			case 1:
				casos_l1[i1] = caso;
				i1++;
				break;
			case 2:
				casos_l2[i2] = caso;
				i2++;
				break;
		}
	}

	segmentacion_t* seg = (segmentacion_t*)malloc(sizeof(segmentacion_t));
	*seg = (segmentacion_t){casos_l0, casos_l1, casos_l2};
	return seg;
}



